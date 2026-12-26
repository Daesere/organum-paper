"""Turns the answers exported from the page into the files that `start.sh finish` reads.

  python3 take.py EXPORT.json

It stops if a box is empty, if an answer was changed after they were fixed, or if the differences that the page showed are
not those of the locked records.py. It never overwrites answers that are already there, and prints no result."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "benchmarks/loop"))
import kinds     # noqa: E402
import records   # noqa: E402


def main(path):
    log = json.loads(Path(path).read_text(encoding="utf-8"))["log"]
    fixed = [e["at"] for e in log if e["part"] == "fixed"]
    a, judged, other = ([{k: e[k] for k in ("key", "value", "at")} for e in log if e["part"] == part] for part in ("record", "difference", "kinds"))
    rs, last = records.rows(), {e["key"]: e for e in a}
    boxes = records.asked(rs)
    left = [k for k in boxes if k not in last]
    if left or not fixed:
        sys.exit(f"not finished: {len(left)} boxes empty, answers {'fixed' if fixed else 'not fixed yet'}")
    if set(last) - set(boxes) or max(e["at"] for e in a) > fixed[0] or judged and min(e["at"] for e in judged) < fixed[0]:
        sys.exit("an unknown box, or an answer given out of order")
    want = {f"{r['id']}|{f}" for r, f, _ in records.differences(rs, last)}
    if {e["key"] for e in judged} != want:
        sys.exit("the differences judged on the page are not those of records.py, or some are not judged yet")
    if {e["key"] for e in other} != {f"{t}|{r['id']}|{f}" for t, r, f, _ in kinds.disputes()}:
        sys.exit("part 2 is not finished")
    out = {records.DIR / "answers.jsonl": a, records.DIR / "judged.jsonl": judged, kinds.DIR / "judged.jsonl": [{"key": e["key"], "value": e["value"]} for e in other]}
    if any(p.exists() for p in out):
        sys.exit("there are answers here already")
    for p, entries in out.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries), encoding="utf-8")
    print("Taken over. Next: start.sh finish")


if __name__ == "__main__":
    main(sys.argv[1])
