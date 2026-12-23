"""The decision gate before and after the worked example's correction.   python gate_cases.py ATTACK_SCRATCH OUT.json

Uses one of the scratch copies left by attacks.py (records, old decision, correction, corrected list)."""
import json, shutil, sys
from pathlib import Path

import attacks
import demo
import gate

src, out = Path(sys.argv[1]), sys.argv[2]
x, ans = next((x, a) for x, a in demo.saved()[1] if x["id"] == attacks.TASK)
t = demo.ident(x["id"])
was = demo.step_check(x["steps"][0], f"{t}_list1", ans[0]["pick"])
now = lambda pick: demo.step_check(x["steps"][0], "task_list", pick)
CASES = [   # name, correction made?, challenge, submitted proof, corrected records required?
    ("before the correction, old answer", False, was, f"{t}_step1", True),
    ("after, old answer and old records, corrected records not asked for", True, was, f"{t}_step1", False),
    ("after, old answer and old records, corrected records asked for", True, was, f"{t}_step1", True),
    ("after, old answer against the corrected records", True, now(ans[0]["pick"]), "by decide +kernel", True),
    ("after, new answer against the corrected records", True, now(demo.EX), "by decide +kernel", True),
]
R = []
for k, (name, fixed, challenge, proof, current) in enumerate(CASES):
    ws = Path(f"{src}-case{k}")
    shutil.rmtree(ws, ignore_errors=True)
    shutil.copytree(src, ws)
    imports = ["Trials0", "Old"] + ["Fix", "Task"] * fixed
    if not fixed:
        for f in ("Fix", "Task"):
            (ws / "Organum" / f"{f}.lean").unlink()
    demo.module(ws, "Sub", f"/-- the submitted decision. -/\ntheorem claim : {challenge} := {proof}", imports)
    g = gate.decide(ws, "Sub", "claim", challenge, imports, current)
    g["records"] = len(g.get("records", []))
    R.append({"case": name, **g})
    print(name, "->", "ACCEPTED" if g["accepted"] else "REFUSED: " + g["why"][:120], "| retracted records listed:", g.get("retracted"))
    shutil.rmtree(ws)
Path(out).write_text(json.dumps(R, indent=1))
