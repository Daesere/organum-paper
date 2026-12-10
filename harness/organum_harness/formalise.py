"""Baseline formaliser: one paper, one call, Lean written against the public library, then a
compile-and-repair loop (at most `max_repairs` repairs). Items that do not fit the library are noted
in the same output. No ablation arms here.

The model sees only the instruction below, the public library and the paper text. Compiling is done
by the harness (`lake env lean` in the package); the compiler's messages are the only feedback.
"""
from __future__ import annotations

import os
import re
from types import SimpleNamespace as NS
import subprocess
import tempfile
from pathlib import Path

from . import reader, records
from .core import FORBIDDEN

INSTRUCTION = """You are formalising the observations in one paper as Lean 4, against the library below.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum`. For each value the
paper reports for a specific material (band gap, formation energy, magnetic moment, or any other quantity
the library has a unit for), write an `Organum.Obs` record: the conditions as a structure of your own, the
value as an integer `Organum.Qty` of a unit from the library (choose the power of ten so the value is a
whole number, as the library's units take an exponent), the source, the kind (measurement, simulation,
summary or copy) and what it was derived from. Name the paper in a list of `Organum.SourceEntry` (its arXiv
number, and a locator such as the table or section the value is in). A `SourceEntry` has three fields, in
this order: `source` (`⟨n⟩`, the number the records use), `name`, `locator`; so one entry is written
`⟨⟨1⟩, "name", "locator"⟩`. Use the library's definitions where one
exists; do not redefine them. Do not use `sorry`, `axiom` or `native_decide`.

Items that you found in the paper but could not write against the library (a quantity with no unit, a
condition the record cannot hold, a claim rather than an observation) are NOT written as Lean. List them
in a doc comment at the end of the file, headed `/-! ## Not fitting`, one line per item starting with `- `,
each with a short reason. If every item fit, write `- none`.

Reply with the code block only."""

_BLOCK = re.compile(r"```(?:lean4?|lean)?\s*\n(.*?)```", re.S)
_FORBID = re.compile(r"\b(" + "|".join(map(re.escape, FORBIDDEN)) + r")\b")


def extract_lean(reply: str) -> str | None:
    m = _BLOCK.findall(reply)
    return max(m, key=len) if m else None


def not_fitting(src: str) -> list[str]:
    m = re.search(r"/-!\s*##\s*Not fitting(.*?)-/", src, re.S)
    return [l.strip()[2:].strip() for l in (m.group(1).splitlines() if m else []) if l.strip().startswith("- ")]


def compile_lean(src: str, package: Path, timeout: int = 600, lean_path: str | None = None) -> tuple[bool, str]:
    """True when `src` compiles with no error and uses none of the forbidden words. `lean_path` adds a
    directory of compiled modules (earlier papers' files) to the search path."""
    bad = sorted(set(_FORBID.findall(src)))
    if bad:
        return False, f"forbidden words: {bad}"
    env = dict(os.environ)
    if lean_path:
        env["LEAN_PATH"] = lean_path + (":" + env["LEAN_PATH"] if env.get("LEAN_PATH") else "")
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "Reading.lean"
        f.write_text(src)
        p = subprocess.run(["lake", "env", "lean", str(f)], cwd=package, capture_output=True, text=True,
                           timeout=timeout, env=env)
    out = (p.stdout + p.stderr).replace(str(f), "Reading.lean")
    return p.returncode == 0, out


MAX_OUTPUT = 128000       # claude-haiku-5-5's maximum output tokens (models API, max_tokens)
MAX_TRUNCATION_RETRIES = 2


def _call(client, model, msgs, max_tokens):
    """One call, streamed (a long reply is refused otherwise). Returns (text, stop_reason, usage)."""
    with client.messages.stream(model=model, max_tokens=max_tokens, messages=msgs,
                                cache_control={"type": "ephemeral"}) as st:
        r = st.get_final_message()
    return "".join(b.text for b in r.content if b.type == "text"), r.stop_reason, r.usage


TOOL = {"name": "get_definitions",
        "description": "Full Lean text of definitions of the reading library, by qualified name as written in the index "
                       "(for example `Kirklin2015.Compound`). Returns each definition with its doc comment and the module to import.",
        "input_schema": {"type": "object", "properties": {"names": {"type": "array", "items": {"type": "string"}}},
                         "required": ["names"]}}
MAX_TOOL_ROUNDS = 8


def _converse(client, model, msgs, max_tokens, tool_fn=None):
    """Like `_call`, but when `tool_fn` is given the model may call `get_definitions`; the tool exchanges are
    appended to `msgs`. Returns (text, stop_reason, usage dict summed over the rounds, number of lookups)."""
    tot = {"input_tokens": 0, "output_tokens": 0, "cache_creation_input_tokens": 0, "cache_read_input_tokens": 0}
    looked = 0
    for rnd in range(MAX_TOOL_ROUNDS + 1):
        kw = dict(model=model, max_tokens=max_tokens, messages=msgs, cache_control={"type": "ephemeral"})
        if tool_fn and rnd < MAX_TOOL_ROUNDS:
            kw["tools"] = [TOOL]
        with client.messages.stream(**kw) as st:
            r = st.get_final_message()
        for k in tot:
            tot[k] += getattr(r.usage, k, 0) or 0
        text = "".join(b.text for b in r.content if b.type == "text")
        uses = [b for b in r.content if b.type == "tool_use"]
        if r.stop_reason != "tool_use" or not uses:
            return text, r.stop_reason, NS(**tot), looked
        msgs.append({"role": "assistant", "content": [
            ({"type": "text", "text": b.text} if b.type == "text" else {"type": "tool_use", "id": b.id, "name": b.name, "input": b.input})
            for b in r.content if b.type in ("text", "tool_use")]})
        msgs.append({"role": "user", "content": [
            {"type": "tool_result", "tool_use_id": b.id, "content": tool_fn(list(b.input.get("names", [])))} for b in uses]})
        looked += len(uses)
    return text, r.stop_reason, NS(**tot), looked


_ARXIV = re.compile(r"\b(\d{4}\.\d{4,5})(?:v\d+)?\b")
_LOC = re.compile(r"\b((?i:tables?|figs?\.?|figures?|eqs?\.?|equations?|appendix|sec(?:tion|s)?\.?)|§)\s*"
                  r"([A-Z]?[0-9]+(?:\.[0-9]+)*[a-z]?|[IVXLC]+\b|[A-Z]\b)")


def _flat(t: str) -> str:
    return re.sub(r"\s+", " ", t.replace("\ufb01", "fi").replace("\ufb02", "fl")).lower()


def source_check(sources: list[dict], obs: list[dict], paper_text: str) -> list[str]:
    """Failures of the source check, as sentences (empty when it passes). Every source number an
    observation uses must have an entry; every entry must carry an arXiv number that appears in the
    paper's text; every table, figure, equation or section it names as a locator must appear in the
    text, and an entry that names none fails."""
    bad = []
    flat, raw = _flat(paper_text), paper_text
    have = {e["id"] for e in sources}
    for n in sorted({o["source"] for o in obs} - have):
        bad.append(f"source number {n} is used by an observation and has no SourceEntry")
    for e in sources:
        text = f'{e["entry_name"]} {e["locator"]}'
        ids = _ARXIV.findall(text)
        if not ids:
            bad.append(f'source {e["id"]}: no arXiv number in name or locator')
        for a in ids:
            if a not in raw:
                bad.append(f'source {e["id"]}: arXiv number {a} is not in the paper text')
        locs = _LOC.findall(e["locator"]) or _LOC.findall(e["entry_name"])
        if not locs:
            bad.append(f'source {e["id"]}: locator {e["locator"]!r} names no table, figure, equation or section')
        for kind, num in locs:
            k = kind.lower().rstrip(".")
            if k.startswith("sec") or k == "§" or k == "appendix":
                ok = (re.search(r"(?m)^\s*(?:appendix\s+)?" + re.escape(num) + r"[\s.]", raw, re.I) or
                      re.search(r"(?:sec(?:tion)?s?\.?|§|appendix)\s*" + re.escape(num) + r"\b", flat)) is not None
            else:
                stem = {"table": "table", "tables": "table", "fig": "fig", "figs": "fig", "figure": "fig",
                        "figures": "fig", "eq": "eq", "eqs": "eq", "equation": "eq", "equations": "eq"}[k]
                pat = {"table": r"tables?", "fig": r"fig(?:ure|s)?\.?", "eq": r"(?:eqs?\.?|equations?)"}[stem]
                ok = re.search(pat + r"\s*" + re.escape(num.lower()) + r"\b", flat) is not None
            if not ok:
                bad.append(f'source {e["id"]}: locator "{kind} {num}" is not in the paper text')
    return bad


def formalise(paper_text: str, library_text: str, package: Path, client, *, model: str = reader.HAIKU,
              max_repairs: int = 3, max_tokens: int = MAX_OUTPUT, lean_path: str | None = None,
              instruction: str | None = None, words: bool = False, index_text: str | None = None,
              tool_fn=None) -> dict:
    """The loop. `attempts` holds, per call, the reply, whether it compiled, the compiler output and the
    tokens used. A reply cut off at `max_tokens` is not compiled: the same request is sent again (up to
    `MAX_TRUNCATION_RETRIES` times in a row) and that does not count as a repair. `ok` is whether the
    last attempt compiled. After a compile, the records and sources are read back and the source check
    is run on them; its failures are reported, they do not trigger a repair. With `words=True` (a defining
    source, `instruction=WORDS_INSTRUCTION`) no records are read back."""
    msgs = reader.build_messages(instruction or INSTRUCTION, paper_text, library_text)
    if index_text is not None:       # the reading files as an index, after the core library
        body = msgs[0]["content"]
        msgs[0]["content"] = body.replace("</library>", "</library>\n\n<index>\n" + index_text + "\n</index>", 1)
    attempts, repairs, trunc_run = [], 0, 0
    while True:
        text, stop, u, looked = _converse(client, model, msgs, max_tokens, tool_fn)
        rec = {"attempt": len(attempts), "reply": text, "stop_reason": stop, "truncated": stop == "max_tokens", "lookups": looked,
               "input_tokens": u.input_tokens, "output_tokens": u.output_tokens,
               "cache_write_tokens": getattr(u, "cache_creation_input_tokens", 0) or 0,
               "cache_read_tokens": getattr(u, "cache_read_input_tokens", 0) or 0}
        src = None if rec["truncated"] else extract_lean(text)
        if rec["truncated"]:
            rec.update(compiled=False, compiler="reply cut off at max_tokens; not compiled")
        elif src is None:
            rec.update(compiled=False, compiler="no ```lean block in the reply")
        else:
            rec["compiled"], rec["compiler"] = compile_lean(src, package, lean_path=lean_path)
            rec["not_fitting"] = not_fitting(src)
        attempts.append(rec)
        if rec["compiled"]:
            break
        if rec["truncated"]:
            trunc_run += 1
            if trunc_run > MAX_TRUNCATION_RETRIES:
                break
            continue                      # same request again; not a repair
        trunc_run = 0
        if repairs == max_repairs:
            break
        repairs += 1
        msgs = msgs + [{"role": "assistant", "content": text},
                       {"role": "user", "content": "The compiler reported:\n\n" + rec["compiler"][:6000] +
                        "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
    last = attempts[-1]
    final = extract_lean(last["reply"]) if not last["truncated"] else None
    out = {"ok": last["compiled"], "repairs": repairs, "truncations": sum(a["truncated"] for a in attempts),
           "attempts": attempts, "final_lean": final, "records": None, "source_failures": None}
    if last["compiled"] and not words:
        x = records.extract(final, package, lean_path)
        out["records"] = x
        out["source_failures"] = source_check(x["sources"], x["obs"], paper_text)
    return out


WORDS_INSTRUCTION = """You are writing the defining words of a field as Lean 4, against the library below, from one source text.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum`. Write only what the
source itself defines or explains, for these topics: materials (what a material or compound is), structure
(crystal structure, cell, sites), conditions (what a reported value depends on, such as functional, spin
treatment, correction scheme, temperature), method (how a value is computed or measured), and the three
properties band gap, formation energy and magnetic moment. A word is a definition (a `structure`,
`inductive` or `def`) with a readable name and a doc comment that says in plain language what it is and
names the passage of the source that defines it. Use the library's definitions where one exists; do not
redefine them. Write no observation records and no values for specific materials. Do not use `sorry`,
`axiom` or `native_decide`.

Things in the source that you could not write as a definition (an equation with no library words to state it
in, a claim rather than a definition) are NOT written as Lean. List them in a doc comment at the end of the
file, headed `/-! ## Not fitting`, one line per item starting with `- `, each with a short reason. If every
item fit, write `- none`.

Reply with the code block only."""

DETECT_INSTRUCTION = """Below are Lean files, each marked `-- FILE: Reading/<module>.lean`. Find definitions in
DIFFERENT files that define the same thing under different words (for example two structures for the
conditions of a band gap with the same fields, or two inductives listing the same functionals). Do not
group things that merely sound alike: the members of a group must be interchangeable, with each field,
constructor and meaning of one matched by one of the other.

Reply with a JSON list in a single ```json code block, one object per group:
{"concept": "<plain-language name>", "members": ["<module>:<fully qualified Lean name>", ...], "reason": "<one sentence>"}
Each group has two or more members from different files. Use only names that occur in the files. If there
are no such groups, reply with `[]`."""

REWRITE_INSTRUCTION = """Below is one Lean file, then the files it should use. Some of its definitions duplicate
definitions in earlier files (the merges listed). For each merge, delete this file's own definition and use the
kept definition instead, written with its qualified name, adding `import Reading.<module>` after
`import Organum` for the module that holds it. Change nothing else: in particular no observation record may
change its value, unit, id, source, kind or derived-from list, and the `/-! ## Not fitting` comment stays.
Reply with the whole corrected file in one ```lean code block."""

COVERAGE_INSTRUCTION = """Below are Lean files of defining words. For each of these seven topics, name the
definitions (as `<module>:<qualified name>`) that cover it, or write GAP if no definition does: materials,
structure, conditions, method, band gap, formation energy, magnetic moment. A definition covers a topic only if
it defines that topic itself, not if it merely mentions it. Reply with a JSON object in a single ```json code
block mapping each topic to a list of names (empty list for GAP)."""


INSTRUCTION_1C = """You are formalising the observations in one paper as Lean 4, against a frozen library.

An observation `Organum.Obs σ π γ μ u` has five slots: its subject (what the value is about), its property
(which quantity), its conditions (what the value depends on), its method (how it was obtained) and its source.
The first four are typed by library classes: a type fills a slot because the library has an instance for it
(`Organum.Subject`, `Organum.Property`, `Organum.Conditions`, `Organum.ObsMethod`). `u` is the unit.

The library has two parts: the core files, in full, and an index of the reading files (one line per word:
module, name, kind, type, a line of documentation). Call `get_definitions` with qualified names to read any
definition in full. The library is FROZEN: define no `structure`, `inductive`, `class`, `abbrev` or `instance`
of your own.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum` and then imports the
reading files whose words you use (`import Reading.<module>`, the module is the first column of the index). For
each value the paper reports for a specific material (band gap, formation energy, magnetic moment, or any other
quantity the library has a unit for), write an `Organum.Obs` record: the value as an integer `Organum.Qty` of a
unit from the library (choose the power of ten so the value is a whole number, as the library's units take an
exponent), with the four slots filled by library types and values built from library words (`PUnit` is allowed
only for a slot the paper says nothing about), the source, the kind (measurement, simulation, summary or copy)
and what it was derived from. If the library has no word for the subject, property, conditions or method of a
value, do not write the record: list it under Not fitting, naming the slot and the missing word. Name the paper
in a list of `Organum.SourceEntry` (its arXiv number, and a locator such as the table or section the value is
in). A `SourceEntry` has three fields, in this order: `source` (`⟨n⟩`, the number the records use), `name`,
`locator`; so one entry is written `⟨⟨1⟩, "name", "locator"⟩`. Do not use `sorry`, `axiom` or `native_decide`.

Items that you found in the paper but could not write against the library (a quantity with no unit, a slot with
no library word, a claim rather than an observation) are NOT written as Lean. List them in a doc comment at the
end of the file, headed `/-! ## Not fitting`, one line per item starting with `- `, each with a short reason. If
every item fit, write `- none`.

Reply with the code block only."""

WORDS_INSTRUCTION_1C = """You are writing the defining words of a field as Lean 4, from one source text, for a library of
observations.

An observation `Organum.Obs σ π γ μ u` has five slots: its subject (what the value is about), its property
(which quantity), its conditions (what the value depends on), its method (how it was obtained) and its source.
The first four are typed by library classes: a type fills a slot by an instance, written
`instance : Organum.Subject T := ⟨⟩` (and likewise `Organum.Property`, `Organum.Conditions`,
`Organum.ObsMethod`). A WORD is a type that fills a slot, or a named value of such a type (a `def`). Define only
words, and give every type `deriving DecidableEq, Repr`. Every word has a doc comment that says in plain
language what it is and names the passage of the source that defines it.

The library has two parts: the core files, in full, and an index of the reading files written so far (one line
per word: module, name, kind, type, a line of documentation). Call `get_definitions` with qualified names to read
any definition in full.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum`. The first source that
needs a type for a slot creates it. Later sources must USE that type (`import Reading.<module>`) or EXTEND it (a
`structure` that `extends` it, or a new type that wraps it). Define a new type for a slot that already has one
only when the existing one cannot be used or extended, and say why in one line in its doc comment, a line
starting `New because:`. Write only what the source itself defines or explains, about subjects (materials,
compounds, crystal structures, sites), properties (band gap, formation energy, magnetic moment), conditions
(functional, spin treatment, correction scheme, temperature) and methods (how a value is computed or
measured). Write no observation records and no values for specific materials. Do not use `sorry`, `axiom` or
`native_decide`.

Things in the source that you could not write as a word are NOT written as Lean. List them in a doc comment at
the end of the file, headed `/-! ## Not fitting`, one line per item starting with `- `, each with a short
reason. If every item fit, write `- none`.

Reply with the code block only."""

DETECT_INSTRUCTION_1C = """Below are Lean files of words, each marked `-- FILE: Reading/<module>.lean`. Find named
VALUES and functions (`def`s that are not types) in DIFFERENT files that define the same thing under different
words. Never group types (`structure`, `inductive`, `class`, or an `abbrev` that is a type): types are not
merged. The members of a group must have the same type (the same signature) and mean the same thing: do not
group things that merely sound alike.

Reply with a JSON list in a single ```json code block, one object per group:
{"concept": "<plain-language name>", "members": ["<module>:<fully qualified Lean name>", ...], "reason": "<one line saying why they mean the same>"}
Each group has two or more members from different files. Use only names that occur in the files. If there
are no such groups, reply with `[]`."""


INSTRUCTION_1D = """You are formalising the observations in one paper as Lean 4, adding words to a library where it must.

An observation `Organum.Obs σ π γ μ u` has five slots: its subject (what the value is about), its property
(which quantity), its conditions (what the value depends on), its method (how it was obtained) and its source.
The first four are typed by library classes: a type fills a slot because there is an instance for it
(`instance : Organum.Subject T := ⟨⟩`, and likewise `Organum.Property`, `Organum.Conditions`,
`Organum.ObsMethod`). `u` is the unit.

The library has two parts: the core files, in full, and an index of the reading files (one line per word:
module, name, kind, type, a line of documentation). Call `get_definitions` with qualified names to read any
definition in full. A word is a type that fills a slot, or a named value of such a type.

REUSE FIRST. Before you write a word, look in the index for one that means the same thing, whatever its name or
slot class, and use it (`import Reading.<module>`) or extend it (a `structure` that `extends` it). Define a new
word or type only when none fits, give every new type `deriving DecidableEq, Repr`, and put one line on why in
its doc comment, a line starting `New because:`. If the paper's subject or property has no word, define it.
Observation records are not words and need no such line.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum` and then imports the
reading files whose words you use. For each value the paper reports for a specific material (band gap,
formation energy, magnetic moment, or any other quantity the library has a unit for), write an `Organum.Obs`
record: the value as an integer `Organum.Qty` of a unit from the library (choose the power of ten so the value
is a whole number, as the library's units take an exponent), with the four slots filled by words (`PUnit` is
allowed only for a slot the paper says nothing about), the source, the kind (measurement, simulation, summary
or copy) and what it was derived from. Name the paper in a list of `Organum.SourceEntry` (its arXiv number, and
a locator such as the table or section the value is in). A `SourceEntry` has three fields, in this order:
`source` (`⟨n⟩`, the number the records use), `name`, `locator`; so one entry is written
`⟨⟨1⟩, "name", "locator"⟩`. Do not use `sorry`, `axiom` or `native_decide`.

Items that you found in the paper but could not write (a quantity with no unit, a claim rather than an
observation) are NOT written as Lean. List them in a doc comment at the end of the file, headed
`/-! ## Not fitting`, one line per item starting with `- `, each with a short reason. If every item fit, write
`- none`.

Reply with the code block only."""


def _json_block(text: str):
    import json
    m = re.findall(r"```(?:json)?\s*\n(.*?)```", text, re.S)
    return json.loads(max(m, key=len)) if m else None


def ask(client, instruction: str, files: str, *, model: str = reader.HAIKU, max_tokens: int = MAX_OUTPUT):
    """One call with `instruction` and the files text; returns (reply text, usage dict)."""
    for _ in range(MAX_TRUNCATION_RETRIES + 1):
        text, stop, u = _call(client, model, [{"role": "user", "content": f"{instruction}\n\n{files}"}], max_tokens)
        if stop != "max_tokens":
            break
    return text, {"input_tokens": u.input_tokens, "output_tokens": u.output_tokens,
                  "cache_write_tokens": getattr(u, "cache_creation_input_tokens", 0) or 0,
                  "cache_read_tokens": getattr(u, "cache_read_input_tokens", 0) or 0}


def repair_loop(client, first: str, check, *, model: str = reader.HAIKU, max_repairs: int = 3,
                max_tokens: int = MAX_OUTPUT):
    """Ask once (`first`), then up to `max_repairs` times with the message `check(src)` returns while it is
    not None. `check` returns None when the file is accepted. Returns (src or None, ok, usages)."""
    msgs, uses, src = [{"role": "user", "content": first}], [], None
    for k in range(max_repairs + 1):
        for _ in range(MAX_TRUNCATION_RETRIES + 1):
            text, stop, u = _call(client, model, msgs, max_tokens)
            uses.append({"input_tokens": u.input_tokens, "output_tokens": u.output_tokens,
                         "cache_write_tokens": getattr(u, "cache_creation_input_tokens", 0) or 0,
                         "cache_read_tokens": getattr(u, "cache_read_input_tokens", 0) or 0})
            if stop != "max_tokens":
                break
        src = extract_lean(text)
        msg = "no ```lean block in the reply" if src is None else check(src)
        if msg is None:
            return src, True, uses
        msgs = msgs + [{"role": "assistant", "content": text},
                       {"role": "user", "content": msg + "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
    return src, False, uses


# $/token for claude-haiku-5-5 (prompts up to 100K tokens): input 0.10, output 0.50 per million;
# cache writes 1.25x and cache reads 0.1x the input price.
HAIKU_PRICE = {"input": 0.10e-6, "output": 0.50e-6, "cache_write": 0.125e-6, "cache_read": 0.01e-6}


def cost(attempts: list[dict]) -> float:
    """Imputed cost of a list of usage dicts (attempts or usages)."""
    return sum(a["input_tokens"] * HAIKU_PRICE["input"] + a["output_tokens"] * HAIKU_PRICE["output"]
               + a["cache_write_tokens"] * HAIKU_PRICE["cache_write"] + a["cache_read_tokens"] * HAIKU_PRICE["cache_read"]
               for a in attempts)
