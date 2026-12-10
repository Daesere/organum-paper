"""MAT-DRAW-1: seed-0 split (fraction 0.2) on the committed MAT-LOAD-1c groups, then one challenge
file per property and level over the groups whose withheld count reaches the level's minimum.
No challenge is run. Usage: python3 -I draw.py OUT_DIR   (writes OUT_DIR/split_*.json, OUT_DIR/challenges/)"""
import json, sys, importlib.util
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import core  # noqa: E402
spec = importlib.util.spec_from_file_location("lg", HERE.parent / "MAT-LOAD-1c" / "lean_group.py")
lg = importlib.util.module_from_spec(spec); spec.loader.exec_module(lg)
LOAD = HERE.parent / "MAT-LOAD-1c" / "data"
OUT = Path(sys.argv[1])
FRACTION, SEED, MIN_GROUPS = 0.2, 0, 30
LEVELS = {80: ((4, 5), 4), 90: ((9, 10), 9), 95: ((19, 20), 19)}   # level: ((k, n), min withheld)
UNITS = {"band_gap": "Organum.Materials.U.eV ({k})", "formation_energy": "Organum.Materials.U.eVPerAtom ({k})",
         "magnetic_moment": "Organum.Materials.U.bohrPerFormulaUnit ({k})"}
summary = json.loads((LOAD / "summary.json").read_text())
table, plan = [], []
for p in UNITS:
    rows = [core.Row.from_dict(d) for d in json.loads((LOAD / f"rows_{p}.json").read_text())]
    g = core.fix_groups(rows, ["system"])
    assert g.digest == json.loads((LOAD / f"groups_{p}.json").read_text())["digest"]
    d = core.draw(g, FRACTION, SEED)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"split_{p}.json").write_text(json.dumps(
        {"seed": SEED, "fraction": FRACTION, "groups_digest": g.digest, "withheld": d.withheld,
         "hidden": d.hidden}, separators=(",", ":")) + "\n")
    for lvl, (kn, m) in LEVELS.items():
        q = [k for k, v in d.withheld.items() if len(v) >= m]
        table.append((p, lvl, len(q), sum(len(d.withheld[k]) for k in q)))
        plan.append((p, lvl, kn, q, rows, g, d))
for r in table: print(*r)
if min(r[2] for r in table) < MIN_GROUPS:
    sys.exit("STOP: fewer than 30 qualifying groups")
for p, lvl, kn, q, rows, g, d in plan:
    ids = {i for k in q for i in g.members[k]}
    sub = [r for r in rows if r.id in ids]
    sg = core.fix_groups(sub, ["system"])
    assert list(sg.members) == q
    sd = core.Draw(SEED, sg.digest, FRACTION, {k: d.withheld[k] for k in q}, {k: d.hidden[k] for k in q})
    k = summary["properties"][p]["exponent k (unit 10^k)"]
    src = {r.id: (lg.source_name(r.id, summary["release"], lg.DERIVED[p]), lg.source_locator(r.id)) for r in sub}
    core.write_challenge(OUT / "challenges" / f"{p}_{lvl}", sub, sg, sd, UNITS[p].format(k=k),
                         summary["release"], src, kn)
