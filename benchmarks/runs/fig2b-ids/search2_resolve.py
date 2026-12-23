"""Search pilot (runs/fig2b-search2) scored strict and resolved, by scoring-rule-search2-cxv3.md (rule 3).
Written before any reply was read. Run from benchmarks/fig2b:  python3 search2_resolve.py ../runs/fig2b-search2 OUT.json"""
import json, sys, collections
from pathlib import Path
sys.path[:0] = [str(Path.cwd()), str(Path.cwd().parent / "reader")]
from combo_run import right, ans_of, parse   # noqa: E402  (the pilot's own reading of the requirement)
from combo import lean_names                  # noqa: E402

def resolve_slot(i, cand, names):
    if not isinstance(i, str): return None
    s = i.strip()
    if s in cand: return s
    by_name = [c for c in cand if names[c] == s]
    if len(by_name) == 1: return by_name[0]
    if "|" not in s:
        m = [c for c in cand if c.split("|")[0].upper() == s.upper()]
        if len(m) == 1: return m[0]
    return None

def resolve(x, a):
    if a is None or "none" in a: return a, True
    names = lean_names(x)
    p = [resolve_slot(i, c, names) for i, c in zip(a["pick"], x["candidates"])]
    return ({"pick": p}, True) if None not in p else (a, False)

def outcome(D, x, a, resolved):
    if a is None: return "ended"
    if resolved:
        a, ok = resolve(x, a)
        if not ok: return "unusable"
    return "right" if right(D, x, a) else "wrong"

def main(root, out):
    root = Path(root); D = json.loads((root / "tasks.json").read_text()); T = {x["id"]: x for x in D["tasks"]}
    R, rep = {}, {}
    for arm in ("alone", "selfcheck", "gated"):
        d = root / f"{arm}-claude-haiku-5-5" / "replies"
        for f in sorted(d.glob("*.json")):
            L = json.loads(f.read_text()); x = T[L["task"]]; atts = L["attempts"]
            for k, m in ((0, "strict"), (1, "resolved")):
                if arm == "gated":
                    hit = next((at for at in atts if outcome(D, x, at["answer"], k) == "right"), None)
                    o = "right" if hit else "ended"     # "none" is an answer here, so running out of tries is never right
                else:
                    o = outcome(D, x, atts[-1]["answer"] if atts else None, k)
                R[(arm, x["id"], m)] = o
    for arm in ("alone", "selfcheck", "gated"):
        rep[arm] = {m: dict(collections.Counter(v for (a, i, mm), v in R.items() if a == arm and mm == m)) for m in ("strict", "resolved")}
    from scipy.stats import binomtest
    ids = sorted(T)
    def mcn(a, b, m):
        x1 = sum(R.get((a, i, m)) == "right" and R.get((b, i, m)) != "right" for i in ids)
        x2 = sum(R.get((a, i, m)) != "right" and R.get((b, i, m)) == "right" for i in ids)
        return {"only_" + a: x1, "only_" + b: x2, "p": round(binomtest(x1, x1 + x2).pvalue, 4) if x1 + x2 else 1.0}
    rep["paired"] = {m: {"gated_vs_alone": mcn("gated", "alone", m), "gated_vs_selfcheck": mcn("gated", "selfcheck", m)} for m in ("strict", "resolved")}
    for m in ("strict", "resolved"):
        al = rep["alone"][m]; w = al.get("wrong", 0) + al.get("unusable", 0) + al.get("ended", 0)
        rep[f"go_no_go_a_{m}"] = f"alone wrong, unusable or no answer on {w} of {sum(al.values())} (GO band 10-48)"
    Path(out).write_text(json.dumps(rep, indent=1)); print(json.dumps(rep, indent=1))

if __name__ == "__main__":
    main(*sys.argv[1:])
