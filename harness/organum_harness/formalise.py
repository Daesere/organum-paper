"""Baseline formaliser: one paper, one call, Lean written against the public library, then a
compile-and-repair loop (at most `max_repairs` repairs). Items that do not fit the library are noted
in the same output. No ablation arms here.

The model sees only the instruction below, the public library and the paper text. Compiling is done
by the harness (`lake env lean` in the package); the compiler's messages are the only feedback.
"""
from __future__ import annotations

import re
import subprocess
import tempfile
from pathlib import Path

from . import reader
from .core import FORBIDDEN

INSTRUCTION = """You are formalising the observations in one paper as Lean 4, against the library below.

Write ONE Lean file, in a single ```lean code block, that starts with `import Organum`. For each value the
paper reports for a specific material (band gap, formation energy, magnetic moment, or any other quantity
the library has a unit for), write an `Organum.Obs` record: the conditions as a structure of your own, the
value as an integer `Organum.Qty` of a unit from the library (choose the power of ten so the value is a
whole number, as the library's units take an exponent), the source, the kind (measurement, simulation,
summary or copy) and what it was derived from. Name the paper in a list of `Organum.SourceEntry` (its arXiv
number, and a locator such as the table or section the value is in). Use the library's definitions where one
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


def compile_lean(src: str, package: Path, timeout: int = 600) -> tuple[bool, str]:
    """True when `src` compiles with no error and uses none of the forbidden words."""
    bad = sorted(set(_FORBID.findall(src)))
    if bad:
        return False, f"forbidden words: {bad}"
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "Reading.lean"
        f.write_text(src)
        p = subprocess.run(["lake", "env", "lean", str(f)], cwd=package, capture_output=True, text=True,
                           timeout=timeout)
    out = (p.stdout + p.stderr).replace(str(f), "Reading.lean")
    return p.returncode == 0, out


def formalise(paper_text: str, library_text: str, package: Path, client, *, model: str = reader.HAIKU,
              max_repairs: int = 3, max_tokens: int = 16000) -> dict:
    """The loop. `attempts` holds, per call, the reply, whether it compiled, the compiler output and the
    tokens used. `ok` is whether the last attempt compiled."""
    msgs = reader.build_messages(INSTRUCTION, paper_text, library_text)
    attempts = []
    for k in range(max_repairs + 1):
        r = client.messages.create(model=model, max_tokens=max_tokens, messages=msgs,
                                   cache_control={"type": "ephemeral"})
        text = "".join(b.text for b in r.content if b.type == "text")
        u = r.usage
        rec = {"attempt": k, "reply": text, "stop_reason": r.stop_reason,
               "input_tokens": u.input_tokens, "output_tokens": u.output_tokens,
               "cache_write_tokens": getattr(u, "cache_creation_input_tokens", 0) or 0,
               "cache_read_tokens": getattr(u, "cache_read_input_tokens", 0) or 0}
        src = extract_lean(text)
        if src is None:
            rec.update(compiled=False, compiler="no ```lean block in the reply")
        else:
            rec["compiled"], rec["compiler"] = compile_lean(src, package)
            rec["not_fitting"] = not_fitting(src)
        attempts.append(rec)
        if rec["compiled"] or k == max_repairs:
            break
        msgs = msgs + [{"role": "assistant", "content": text},
                       {"role": "user", "content": "The compiler reported:\n\n" + rec["compiler"][:6000] +
                        "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
    return {"ok": attempts[-1]["compiled"], "repairs": len(attempts) - 1, "attempts": attempts,
            "final_lean": extract_lean(attempts[-1]["reply"])}


# $/token for claude-haiku-5-5 (prompts up to 100K tokens): input 0.10, output 0.50 per million;
# cache writes 1.25x and cache reads 0.1x the input price.
HAIKU_PRICE = {"input": 0.10e-6, "output": 0.50e-6, "cache_write": 0.125e-6, "cache_read": 0.01e-6}


def cost(attempts: list[dict]) -> float:
    return sum(a["input_tokens"] * HAIKU_PRICE["input"] + a["output_tokens"] * HAIKU_PRICE["output"]
               + a["cache_write_tokens"] * HAIKU_PRICE["cache_write"] + a["cache_read_tokens"] * HAIKU_PRICE["cache_read"]
               for a in attempts)
