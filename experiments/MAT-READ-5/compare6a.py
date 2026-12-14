"""MAT-READ-6a step 5, code only: the 25 drawn numbers, Opus's record against the bench key and 5f's two reads. Which record stands
for which number was matched by hand (MATCH). No model call.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u compare6a.py"""
import json
import re

import build5i
import run6a

SLOTS = build5i.SLOTS
MATCH = {"T3r4c5.v1": "br_MoS2", "T3r8c5.v1": "br_ZrS2", "T3r6c4.v1": "bm_WS2", "T3r10c2.v2": "mx_hBN_paleari",
         "T3r14c3.v1": "ms_WS2", "T3r11c2.v2": "mx_MoS2_jena", "T3r4c4.v1": "bm_MoS2", "T3r16c2.v1": "mx_WTe2_dixit",
         "T3r5c4.v1": "bm_MoSe2", "T3r11c3.v1": "ms_MoS2", "T2r1c41.v1": "tWSe2m202", "T5r14c4.v1": "pps5_rmggac",
         "T4r6c4.v1": "mggac_Pb", "T1r2c2.v1": "maeScan", "T4r6c5.v1": "rmggac_Pb", "S123.v1": "cohMae_scan",
         "S475.v20": "wse2Hbn_A1s_202", "S179.v7": "wse2Lines", "S466.v1": "ws2Mass", "S128.v3": "cbMoSe2P",
         "T3r8c4.v1": "bm_ZrS2", "T2r15c3.v1": "surfMareMggac", "S475.v5": "ws2SiO2_B1s", "S157.v1": None, "T1r3c4.v1": "mareRmggac"}


def opus_word(t: str) -> str:
    return "none" if t.startswith("PUnit") else build5i.word(t)


def main():
    rec = json.loads((run6a.OUT / "records.json").read_text())
    sec = {i: x["key"] for x in json.loads((run6a.OUT / "prompts.json").read_text()) for i in x["ids"]}
    sec["S179.v7"] = "P2-2.1.1"      # its sentence is in 2.1.1; build6a had listed it under 2.1.2 (see opus6a.md)
    reads = build5i.reads5f()
    drawn = json.loads((run6a.HERE / "draw5i.json").read_text())["numbers"]
    rows, tally = [], {who: {s: [0, 0] for s in SLOTS} for who in ("opus", "r1", "r2")}
    for n in drawn:
        k, i = n["paper"], n["id"]
        o = next((r for r in rec[sec[i]] if r["name"].split(".")[-1] == MATCH[i]), None)
        assert o or MATCH[i] is None, i
        row = {"id": i, "record": MATCH[i]}
        ow = {s: opus_word(o[t]) for s, t in zip(SLOTS, "SPCM")} if o else None
        for who, w in [("opus", ow), ("r1", reads["r1", k, i]["words"]), ("r2", reads["r2", k, i]["words"])]:
            if w is None:
                row[who] = None
                continue
            row[who] = {s: [w[s], build5i.key_ok((k, i), s, w[s])] for s in SLOTS}
            for s in SLOTS:
                tally[who][s][0] += row[who][s][1]
                tally[who][s][1] += 1
        row["unit"] = [o["unit"].split(" ")[0].lstrip("(") if o else None] + [reads[r, k, i]["unit"] for r in ("r1", "r2")]
        row["extent"] = [o["extent"].split(".")[-1].split()[0] if o else None] + [reads[r, k, i]["extent"] for r in ("r1", "r2")]
        row["kind"] = [o["kind"].split(".")[-1] if o else None] + [(reads[r, k, i]["record"] or {}).get("obs_kind") for r in ("r1", "r2")]
        row["status5f"] = [reads[r, k, i]["status"] for r in ("r1", "r2")]
        rows.append(row)
    (run6a.OUT / "compare.json").write_text(json.dumps({"rows": rows, "tally": tally}, indent=1, ensure_ascii=False))
    mark = lambda x: "-" if x is None else f"{x[0].replace('new:', '*').split('.')[-1] if not x[0].startswith('new:') else '*' + x[0].split('.')[-1]}{'' if x[1] else ' ✗'}"
    for r in rows:
        print(f"{r['id']:11} {str(r['record'])}")
        for s in SLOTS:
            print(f"    {s[:4]}  O {mark(r['opus'] and r['opus'][s]):36} 1 {mark(r['r1'][s]):36} 2 {mark(r['r2'][s])}")
        print("    unit", r["unit"], "extent", r["extent"], "kind", r["kind"], "5f", r["status5f"])
    for who, t in tally.items():
        print(who, {s: f"{a}/{b}" for s, (a, b) in t.items()})


if __name__ == "__main__":
    main()
