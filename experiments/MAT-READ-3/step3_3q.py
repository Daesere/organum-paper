"""MAT-READ-3q step 3 (code only): the item text stage 2 saw, in 3p, for the band-gap blocks it gave "Dimensionless". Writes step3_3q.md."""
import json
import re
from pathlib import Path

import run3p  # sets the harness path; reader() builds 3p's reader without a model
from rescore3q import H, PAPER, RUNS

HERE = Path(__file__).resolve().parent
UNIT = re.compile(r"(?<![A-Za-z])(?:m?eV|meV|Ry|Ha|kcal/mol|kJ/mol|GPa)(?![A-Za-z])")


def main():
    out, blocks = [], {}
    r = run3p.reader(PAPER, "r1", None, {})
    T = next(t for t in r.parsed["tables"] if t["caption"].startswith("Band gap of different"))
    for run_ in RUNS:
        res = json.loads((H / "3p" / f"read_{run_}" / f"{PAPER}.json").read_text())
        for it in res["items"]:
            u = str((it.get("s2") or {}).get("unit") or "")
            if it["unit"] in T["rows"] and "Dimensionless" in u + str(it.get("unit_word")):
                blocks.setdefault(it["unit"], {}).setdefault(run_, []).append(it)
    texts = []
    for uid in sorted(blocks, key=T["rows"].index):
        its = max(blocks[uid].values(), key=len)
        lines = []
        for it in its:
            v, cid = it["values"][0]["text"], it["cells"][0]
            lines.append(f"  {it['id']}: \"{v}\" (cell {cid}) -- {r.cell_name(cid)}")     # 3p's line: no "unit:" part
        text = f"[{uid}] {r.unit_context(uid)}\n{r._caption_of(uid)}numbers:\n" + "\n".join(lines)
        texts.append((uid, {k: len(v) for k, v in blocks[uid].items()}, text))
    hits = {uid: UNIT.findall(t) for uid, _, t in texts}
    tex = (H / "3p" / "src" / PAPER / "MGGACcor.tex").read_text(errors="replace")
    a = tex.rfind(r"\begin{table}", 0, tex.index("Band gap of different"))
    b = tex.index(r"\end{table}", a)
    first, last = tex[:a].count("\n") + 1, tex[:b].count("\n") + 1
    live = "\n".join(re.sub(r"(?<!\\)%.*", "", x) for x in tex[a:b].split("\n"))
    methods_hits = UNIT.findall(r.methods)
    out = ["# MAT-READ-3q step 3: the item text stage 2 saw for the band-gap blocks given \"Dimensionless\" in 3p (code only)", "",
           f"Blocks (rows of table {T['label']}) with at least one number given Dimensionless: {len(texts)}. Numbers per read are listed per block.", "",
           f"- A unit (eV, meV, Ry, Ha, kcal/mol, kJ/mol, GPa) in the item text of any of these blocks: "
           f"{'none' if not any(hits.values()) else {k: v for k, v in hits.items() if v}}.",
           f"- In the LaTeX table itself (MGGACcor.tex lines {first}-{last}: caption, header, rows, table notes, comments removed): "
           f"{UNIT.findall(live) or 'none'}.",
           f"- In the methods section sent with the same prompt: {methods_hits or 'none'}. The unit-word list in that prompt names eV among all other units.", ""]
    for uid, n, t in texts:
        out += [f"## {uid} (numbers given Dimensionless: {n})", "", "```", t, "```", ""]
    (HERE / "step3_3q.md").write_text("\n".join(out) + "\n")
    print("\n".join(out[:8]))
    print(texts[0][2]); print(texts[-1][2])


if __name__ == "__main__":
    main()
