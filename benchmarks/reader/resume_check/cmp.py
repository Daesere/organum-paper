import json, sys
from pathlib import Path
ref, got, k = Path(sys.argv[1]) / "t", Path(sys.argv[2]) / "t", sys.argv[3]
SKIP = {"manifest.json", "interrupted.json", "judge-headline.json"}   # run-level judge-headline.json is meta
def norm(x):
    if isinstance(x, dict):
        return {a: norm(b) for a, b in x.items() if a not in ("seconds", "started", "interrupted_calls")}
    if isinstance(x, list):
        return [norm(v) for v in x]
    return x
bad = []
def files(root):
    return {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file() and ".lake" not in p.parts
            and ".git" not in p.parts and "events" not in p.name and not p.name.startswith("out-")}
fr, fg = files(ref), files(got)
extra = sorted(f for f in fg - fr if not f.endswith("interrupted.json"))
if extra: bad.append(f"extra files {extra}")
if fr - fg: bad.append(f"missing files {sorted(fr - fg)}")
for f in sorted(fr & fg):
    a, b = (ref / f).read_bytes(), (got / f).read_bytes()
    if f.endswith(".json") and Path(f).name not in SKIP or f.endswith("papers/") :
        try:
            a, b = norm(json.loads(a)), norm(json.loads(b))
        except ValueError:
            pass
    elif Path(f).name in SKIP:
        continue
    if a != b: bad.append(f"differs {f}")
# no saved file written in both launches
def puts(f):
    return [json.loads(l)["what"].split(" ", 1)[1] for l in open(f) if json.loads(l)["what"].startswith("put-after")] if Path(f).exists() else []
first, second = puts(Path(sys.argv[2]) / f"events-{k}.jsonl"), puts(Path(sys.argv[2]) / "events-0.jsonl")
# a paper's saved files (replies, verdicts, result) are written once; accepted/ and library/ files may be put back
once = lambda n: n.split("/")[0] in ("TA", "TB", "TC") and not n.endswith(("interrupted.json", ".started")) \
    and n.split("/")[1] not in ("claim.json", "lookup-files.json", "source.json", "text.txt", n.split("/")[0] + ".lean")   # derived again, checked equal above
twice = sorted(set(n for n in first if once(n)) & set(n for n in second if once(n)))
inter = [json.loads(p.read_text()) for p in got.glob("papers/*/interrupted.json")]
print(json.dumps({"k": int(k), "bad": bad, "rewritten": twice, "interrupted": inter}))
