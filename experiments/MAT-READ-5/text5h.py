"""MAT-READ-5h, code only: what stage 2 and stage 4 saw of the sentences about a table, the prose numbers that repeat or
summarise table data, and the claims, on the saved 5f reads. Writes text5h.md. No model call.

  python3 text5h.py

The prompts are rebuilt by the pipeline's own code with the model call stubbed out: stage 2's block prompt over the numbers stage 2
had (5e's run), stage 4's writing prompts as 5f built them (run5f.prepare, so Lean builds the saved words again). Stage 4's
repair and widening calls are not rebuilt. Which sentences refer to a table is decided by the rules below; which prose numbers
repeat a cell, or are a statistic over a table, is my reading (PAIRS, STATS)."""
import collections
import json
import os
import random
import re
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="text5h-")          # before run5f: its default is the real 5f folder
sys.path.insert(0, str(HERE))
import run5f  # noqa: E402
from run5f import labels_of, run3d, run3p  # noqa: E402
from step4_3p import SRC  # noqa: E402
from organum_harness import latexparse  # noqa: E402

F = Path.home() / "organum-data" / "mat-read-5" / "5f"
P4104, P2103 = "2104.10991", "2103.17110"
RUNS = ("r1", "r2")
KEPT = ("record", "condition of record")
METHOD = r"\b(?:SCAN|MGGAC|rMGGAC)\b"

# table: the units whose numbers are the table's; how a sentence can refer to it (R \ref, N "Table N", C a row and a column named,
# W a row named alone, only where the row's name is specific, F the table's footnote paragraph)
TABLES = {
    P4104: [
        {"name": "Table II (errors over 41 solids and others)", "units": "T2r", "label": "T2", "n": None, "notes": [],
         "row": r"lattice constant|bulk modul|cohesive|band ?gap|surface energ|adsorption|\b(?:LC|BM|COH)(?:20|41)\b|SBG31", "col": METHOD,
         "alone": r"\b(?:LC|BM|COH)(?:20|41)\b|SBG31"},
        {"name": "Table III (band gaps)", "units": "T3r", "label": "T3", "n": None, "notes": ["S150", "S151"],
         "row": r"HfS2|HfSe2|MoS2|MoSe2|MoTe2|WS2|WSe2|WTe2|ZrS2|ZrSe2|h-BN|black phosphorene|TMDC", "col": METHOD,
         "alone": r"HfS2|HfSe2|MoS2|MoSe2|MoTe2|WS2|WSe2|WTe2|ZrS2|ZrSe2|h-BN|black phosphorene"},
        {"name": "Table V (thermochemistry)", "units": "T5r", "label": "T5", "n": None, "notes": ["S189"],
         "row": r"AE6|G2/148|EA13|IP13|PA8|DC9|HC7|BH76RC|HTBH38|NHTBH38|HB6|DI6|PPS5|CT7|S22|WATER27|TMAE|barrier height|thermochemi|non-?covalent", "col": METHOD,
         "alone": r"AE6|G2/148|EA13|IP13|PA8|DC9|HC7|BH76RC|HTBH38|NHTBH38|HB6|DI6|PPS5|CT7|S22\b|WATER27|TMAE"},
    ],
    P2103: [
        {"name": "Table 1 (reduced mass, binding energy; parsed as one row)", "units": "T2r", "label": None, "n": r"\bTables?\s*1\b", "notes": [], "split": {"S447": "K", "S471": "N"},
         "row": r"WS ?2|MoS ?2|MoSe ?2|WSe ?2|MoTe ?2", "col": r"(?i:reduced (?:exciton )?mass|binding energ)", "alone": None},
        {"name": "Table 2 (RMS radii; parsed as the sentences S475, S482)", "units": ("S475", "S482"), "label": None, "n": r"\bTables?\s*2\b", "notes": [],
         "row": r"WS ?2|MoS ?2|MoSe ?2|WSe ?2|MoTe ?2", "col": r"(?i:RMS radi|Bohr radi|exciton radi)", "alone": None},
    ],
}

# prose number -> table cell of the same row with the same value: (paper, prose unit, value, cell, row)
PAIRS = [(P4104, "S113", "38", "T2r2c4", "lattice constant MAE, rMGGAC"), (P4104, "S118", "8.5", "T2r5c4", "bulk modulus MAE, rMGGAC"),
         (P4104, "S118", "11.5", "T2r5c3", "bulk modulus MAE, MGGAC"), (P4104, "S119", "7.5", "T2r5c2", "bulk modulus MAE, SCAN"),
         (P4104, "S120", "4.6", "T2r7c4", "BM20 MAE, rMGGAC"), (P4104, "S122", "0.30", "T2r8c4", "cohesive MAE, rMGGAC"),
         (P4104, "S122", "0.36", "T2r8c3", "cohesive MAE, MGGAC"), (P4104, "S123", "0.19", "T2r8c2", "cohesive MAE, SCAN"),
         (P4104, "S160", "1.8", "T3r11c2", "monolayer MoS2 gap, Exp. (1.80 among three)"), (P4104, "S160", "1.29", "T3r4c2", "bulk MoS2 gap, Exp."),
         (P2103, "S413", "168.6", "T2r1c55", "WSe2 binding energy [131]"), (P2103, "S427", "0.2", "T2r1c47", "WSe2 reduced mass [131]"),
         (P2103, "S438", "0.2", "T2r1c47", "WSe2 reduced mass [131]"), (P2103, "S466", "0.15", "T2r1c33", "WS2 reduced mass (prose cites 221, table 130)")]


def refs_of():
    """{table id: its label} and {sentence id: labels it refs}, from a second parse in which \\ref keeps its label."""
    labels = []

    class Keep:
        def sub(self, _repl, s):
            def one(m):
                labels.append(m.group(0)[m.group(0).index("{") + 1:-1])
                return f"[ref:{len(labels) - 1}]"
            return old.sub(one, s)

    old = latexparse._REF
    plain = latexparse.load(SRC / P4104)
    latexparse._REF = Keep()
    marked = latexparse.load(SRC / P4104)
    latexparse._REF = old
    assert [u["id"] for u in plain["units"]] == [u["id"] for u in marked["units"]]
    tex = latexparse.strip_comments((SRC / P4104 / "MGGACcor.tex").read_text(errors="replace"))
    envs = [re.findall(r"\\label\{([^}]*)\}", m.group(2)) for m in re.finditer(r"\\begin\{(table\*?)\}(.*?)\\end\{\1\}", tex, re.S)]
    envs = [e[0] for e in envs if e and e[0] != "solids"]           # "solids" is a one-column list, not one of the five tables
    assert len(envs) == len(plain["tables"]) == 5, envs
    said = {u["id"]: {labels[int(i)] for i in re.findall(r"\[ref:(\d+)\]", u["text"])} for u in marked["units"]}
    return {f"T{n}": e for n, e in enumerate(envs, 1)}, said


def capture():
    """{paper: [stage-2 prompts]}, {paper: [stage-4 prompts]} (both reads), and the r1 readers."""
    s2 = {}
    for k in (P4104, P2103):
        r = run3p.reader(k, "r1", None, labels_of("r1", k))
        live = [it for it in r.items if it["kind"] == "data" and it["status"] is None]
        s2[k] = [r.block_prompt("", b, "") for b in r.block_batches(live)]
    _L, readers = run5f.prepare()
    s4 = collections.defaultdict(list)
    counts = {}
    for (run_, k), r in readers.items():
        r.m.json = lambda stage, model, prompt, k=k: s4[k].append(prompt) or []
        r.write_records()
        counts[(run_, k)] = len(r.items4)
    print("records to write:", counts)
    return s2, s4, {k: readers[("r1", k)] for k in (P4104, P2103)}


def got(sid, text, mine, prompts, own, methods):
    """How a referring sentence reached the calls that held this table's numbers."""
    calls = [p for p in prompts if any(f"  {i}: \"" in p for i in mine)]
    assert calls
    if text in own:
        return "context"
    if text in methods:
        return "methods"
    n = sum(text in p for p in calls)
    return f"other block ({n}/{len(calls)} calls)" if n else "-"


def step1(out, s2, s4, readers, reads):
    labels, said = refs_of()
    out += ["## Step 1: sentences that refer to a table", "",
            "Rules: R = \\ref to the table; N = \"Table N\"; C = names a row and a column in one sentence; W = names a specific row, no column;",
            "F = the table's footnote paragraph; K = the caption as sentences (the PDF parser split it off the table; added by hand, as is S471,",
            "whose \"Table 1\" was split off it). A column name alone (SCAN, MGGAC, rMGGAC) is not counted.",
            "Stage 2 / stage 4: \"context\" = in the text shown for the table's own numbers; \"methods\" = in the methods section, which every",
            "prompt carries; \"other block\" = in a call with the table's numbers only as another number's text; \"-\" = not received.", ""]
    summary = []
    for k in (P4104, P2103):
        r, res = readers[k], reads[("r1", k)]
        units = r.parsed["units"]
        for t in TABLES[k]:
            mine_units = {u["id"] for u in units if (u["id"].startswith(t["units"]) if isinstance(t["units"], str) else u["id"] in t["units"])}
            mine = [i["id"] for i in res["items"] if i["kind"] == "data" and i["unit"] in mine_units]
            own = " ".join(r.unit_context(u) + " " + r._caption_of(u) for u in mine_units)
            label = labels.get(t["label"]) if t["label"] else None
            rows = []
            for u in units:
                if u["kind"] == "row" or u["id"] in mine_units:
                    continue
                text, rules = u["text"], []
                if label and label in said.get(u["id"], ()):
                    rules.append("R")
                if t["n"] and re.search(t["n"], text):
                    rules.append("N")
                col = re.search(t["col"], text)
                if col and re.search(t["row"], text):
                    rules.append("C")
                elif t["alone"] and re.search(t["alone"], text):
                    rules.append("W")
                if u["id"] in t["notes"]:
                    rules.append("F")
                rules += [c for c in t.get("split", {}).get(u["id"], "") if c not in rules]
                if not rules:
                    continue
                nums = sum(1 for i in res["items"] if i["kind"] == "data" and i["cand"] == u["id"] and i["values"])
                a = got(u["id"], text, mine, s2[k], own, r.methods)
                b = got(u["id"], text, mine, s4[k], own, r.methods)
                rows.append((u["id"], "".join(rules), nums, a, b, text))
            cap = ""
            if isinstance(t["units"], str):
                tab = next(x for x in r.parsed["tables"] if x["id"] == t["units"][:-1])
                cap = tab.get("caption") or ""
            out += [f"### {k}, {t['name']}: {len(mine)} numbers", ""]
            if cap:
                out += [f"Caption, {len(cap)} characters; both stages receive the first {min(300, len(cap))}.",
                        f"- received: {cap[:300]}", f"- cut: {cap[300:] or '(nothing)'}", ""]
            if isinstance(t["units"], tuple):            # the radii table: its caption went to a one-number block of the parser's
                other = next(x for x in r.parsed["tables"] if x["id"] == "T1")["caption"]
                seen = lambda ps: any(other[:200] in p for p in ps if any(f"  {i}: \"" in p for i in mine))
                out += [f"The table's caption ({len(other)} characters) is attached to the parser's block T1, which holds one number. In a call with "
                        f"these {len(mine)} numbers: stage 2 {'yes' if seen(s2[k]) else 'no'}, stage 4 {'yes' if seen(s4[k]) else 'no'}.", f"- {other}", ""]
            out += ["| unit | rules | data numbers in it | stage 2 | stage 4 | sentence |", "|---|---|---|---|---|---|"]
            out += [f"| {a} | {b} | {c} | {d} | {e} | {f.replace('|', '/')} |" for a, b, c, d, e, f in rows] + [""]
            strong = [x for x in rows if set(x[1]) & set("RNFK")]
            have = lambda xs, j: sum(x[j] != "-" for x in xs)
            no = [x for x in rows if not x[2]]
            summary.append((k, t["name"].split(" (")[0], len(mine), len(cap), len(rows), len(strong), have(strong, 3), have(strong, 4),
                            len(no), have(no, 3), have(no, 4), sum(x[3] == "context" for x in rows), sum(x[4] == "context" for x in rows)))
    return summary


def rec_line(res, iid):
    it = next(i for i in res["items"] if i["id"] == iid)
    rec = next((x for x in res["records"] if x["item"] == iid), None)
    if it["status"] in KEPT:
        return f"kept: {rec['exprs']['subject'][:70]}; {rec['types']['P']}; {rec['obs_kind']}" if rec else f"kept: {it['status']}"
    why = "; ".join(it.get("notes") or [])[:110]
    return f"lost: {it['status']} ({why or (rec or {}).get('why', '')[:110]})"


def step2(out, reads):
    out += ["## Step 2: prose numbers that repeat or summarise table data", "", "### (i) A prose number that repeats a cell of the same row", "",
            "| paper | row | read | prose number and its end | table cell and its end | both kept |", "|---|---|---|---|---|---|"]
    counts = collections.Counter()
    for k, unit, num, cell, row in PAIRS:
        for run_ in RUNS:
            res = reads[(run_, k)]
            p = next(i["id"] for i in res["items"] if i["cand"] == unit and i["values"] and i["values"][0]["num"].rstrip(".,") == num)
            c = next(i["id"] for i in res["items"] if i["cand"] == cell and i["values"])
            st = {x: next(i["status"] for i in res["items"] if i["id"] == x) in KEPT for x in (p, c)}
            counts[(k, run_, "pairs")] += 1
            counts[(k, run_, "both")] += st[p] and st[c]
            counts[(k, run_, "prose")] += st[p]
            counts[(k, run_, "cell")] += st[c]
            if st[p] and st[c]:
                a, b = (next(x for x in res["records"] if x["item"] == i) for i in (p, c))
                counts[(k, run_, "same subject and property")] += (a["types"]["S"], a["types"]["P"], a["exprs"]["subject"]) == (b["types"]["S"], b["types"]["P"], b["exprs"]["subject"])
            out.append(f"| {k} | {row} | {run_} | {p} = {num}: {rec_line(res, p)} | {c}: {rec_line(res, c)} | {'yes' if st[p] and st[c] else 'no'} |")
    out += [""]
    return counts


def stats_block(out, reads):
    masses = (0.35, 0.44)
    out += ["### (ii) A prose statistic over table values", "",
            "2104.10991: none. Its prose MAE and MARE values either repeat Table II (above; Table II's own rows are statistics over data the",
            "paper does not print) or are over data that is in no table (the harmonium atoms, literature values for other methods).", "",
            "2103.17110: two sentences.", ""]
    for unit, what in (("S484", "MoSe2 reduced mass, \"up to 70% deviation\" from the calculated 0.27"),
                       ("S485", "other materials, \"of the order of 10-15 %\"")):
        for run_ in RUNS:
            res = reads[(run_, P2103)]
            for i in res["items"]:
                if i["cand"] == unit and i["values"] and i["values"][0]["num"].rstrip(".,") in ("70", "10", "15"):
                    out.append(f"- {unit} {run_}, {i['values'][0]['num']} ({what}): {rec_line(res, i['id'])}")
    out += ["", "Recomputed from Table 1's MoSe2 masses (0.35, 0.44) against 0.27: relative to 0.27, "
            + ", ".join(f"{(m - 0.27) / 0.27:.0%}" for m in masses) + "; relative to the measured value, "
            + ", ".join(f"{(m - 0.27) / m:.0%}" for m in masses) + ". Neither gives 70%: **no match**. The 10-15% cannot be recomputed:",
            "the calculated values it compares with are not in the paper's tables.", ""]


# why the judge failed a claim (my reading of its reasons): per (read, paper), item ids; every other failed claim is "content"
SCALE = {("r1", P4104): "S28 S81 S104 S106 S107 S118 S119 S122 S140", ("r1", P2103): "S315 S484", ("r2", P4104): "S28 S104 S106 S118 S119 S122",
         ("r2", P2103): "S98 S292 S315 S484"}
BOTH = {("r1", P2103): "S157 S205", ("r2", P2103): "S157 S205"}           # lost decimal point and a citation fused into the number
GLYPH = {("r1", P2103): "S98 S275 S296", ("r2", P2103): "S275"}           # a garbled sign or fused digits only
CLASSES = (("lost decimal point only", SCALE), ("decimal point and fused citation", BOTH), ("garbled glyph", GLYPH))


def why_failed(run_, k, item):
    return next((n for n, m in CLASSES if item.removesuffix(".c") in m.get((run_, k), "").split()), "content")


def step3(out, reads):
    out += ["## Step 3: claims", ""]
    rows = []
    for k in (P4104, P2103):
        for run_ in RUNS:
            res = reads[(run_, k)]
            items = {i["id"]: i for i in res["items"]}
            cl = res["claims"]
            status = collections.Counter(items[c["item"]]["status"] for c in cl)
            flagged = [c for c in cl if items[c["item"]]["status"] == "failed check"]
            fl = collections.Counter("judge: different" if c.get("verdict") == "different" else "vacuous" if c.get("vacuous") or c.get("vacuous_code") else "other"
                                     for c in flagged)
            why = collections.Counter(why_failed(run_, k, c["item"]) for c in flagged)
            func = [c for c in cl if k == P4104 and re.search(METHOD, items[c["item"]]["quote"])]
            rows.append({"paper": k, "read": run_, "candidates": sum(i["kind"] == "claim" for i in res["items"]), "reached": len(cl),
                         "with Lean": sum(bool(c.get("outcome")) for c in cl),
                         "before judge": collections.Counter(c["outcome"] for c in cl if c.get("outcome")), "status": status, "flagged": fl, "why": why,
                         "name a method": (len(func), sum(items[c["item"]]["status"].startswith("claim ") for c in func))})
    out += ["| measure | " + " | ".join(f"{x['paper']} {x['read']}" for x in rows) + " |", "|---|" + "---|" * len(rows)]
    line = lambda name, fn: out.append(f"| {name} | " + " | ".join(str(fn(x)) for x in rows) + " |")
    line("stage-1 claim candidates (label claim or both)", lambda x: x["candidates"])
    line("reached stage 5", lambda x: x["reached"])
    line("a Lean statement compiled", lambda x: x["with Lean"])
    for o in ("proved", "disproved", "open"):
        line(f"... {o}, before the judge", lambda x, o=o: x["before judge"][o])
    for o in ("proved", "disproved", "open"):
        line(f"ended {o}", lambda x, o=o: x["status"]["claim " + o])
    line("ended failed: judge said different", lambda x: x["flagged"]["judge: different"])
    for n in [c[0] for c in CLASSES] + ["content"]:
        line(f"... judge's reason: {n}", lambda x, n=n: x["why"][n])
    line("ended failed: vacuous", lambda x: x["flagged"]["vacuous"])
    for s in ("word not definable", "no value stated", "out of scope", "no compile after 3 rounds"):
        line(f"ended {s}", lambda x, s=s: x["status"][s])
    line("sentence names SCAN, MGGAC or rMGGAC / ended proved, disproved or open", lambda x: "%d / %d" % x["name a method"] if x["paper"] == P4104 else "n/a")
    pool = [(k, c) for k in (P4104, P2103) for c in reads[("r1", k)]["claims"]]
    sample = random.Random(0).sample(pool, 20)
    out += ["", f"### 20 claims (seed 0, from r1's {len(pool)}, both papers)", ""]
    for n, (k, c) in enumerate(sample, 1):
        res = reads[("r1", k)]
        it = next(i for i in res["items"] if i["id"] == c["item"])
        out += [f"**{n}. {k} {c['item']}** — {it['status']}"
                + (f" (stage 5: {c['outcome']}; judge: {c.get('verdict')})" if c.get("outcome") else f" (stage 5 gave no statement: {c.get('reason')})"),
                "", f"> {it['quote'][:500]}", ""]
        if c.get("outcome"):
            out += ["```lean", (c.get("stmt") or "").strip()[:900], "```"]
            if c.get("verdict") != "same":
                out += [f"Judge: {c.get('why', '')[:300]}"]
            out += [""]
    return rows


def main():
    reads = {(run_, k): json.loads((F / f"read_{run_}" / f"{k}.json").read_text()) for run_ in RUNS for k in (P4104, P2103)}
    s2, s4, readers = capture()
    out = ["# MAT-READ-5h listings (generated by text5h.py)", ""]
    summary = step1(out, s2, s4, readers, reads)
    counts = step2(out, reads)
    stats_block(out, reads)
    step3(out, reads)
    (HERE / "text5h.md").write_text("\n".join(out) + "\n")
    print("paper table numbers caption rows RNF s2 s4 nonum s2 s4 ctx2 ctx4")
    for x in summary:
        print(*x, sep=" | ")
    for key in sorted(counts):
        print(key, counts[key])
    print("\n".join(out[out.index("## Step 3: claims"):][:24]))


if __name__ == "__main__":
    main()
