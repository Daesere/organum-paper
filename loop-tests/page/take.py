"""Turns the answers exported from the page into the files that `start.sh finish` reads.

  python3 take.py EXPORT.json

It follows benchmarks/loop/AMENDMENT-2.md with the locked records.py: the 10 trials must be the drawn ones, the AI must have read
every trial, no answer may come after they were fixed, and every difference must be settled. It never overwrites answers that are
already there, and prints no result."""
import base64
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "benchmarks/loop"))
import kinds     # noqa: E402
import records   # noqa: E402


def main(path):
    log = json.loads(Path(path).read_text(encoding="utf-8"))["log"]
    part = lambda name: [{k: e[k] for k in ("key", "value", "at")} for e in log if e["part"] == name]
    a, settled, other, draws, fixed = map(part, ("record", "difference", "kinds", "draw", "fixed"))
    replies = [{"trial": e["key"], **(r := json.loads(e["value"])), "text": bytes(b ^ (i * 7 + 91) % 256 for i, b in enumerate(base64.b64decode(r["text"]))).decode(), "at": e["at"]}
               for e in part("ai")]
    rs, last = records.rows(), {e["key"]: e for e in a}
    if len(draws) != 1 or len(fixed) != 1:
        sys.exit("not finished: the trials are not drawn, or the answers are not fixed")
    start, end, drawn = draws[0]["at"], fixed[0]["at"], json.loads(draws[0]["value"])
    earlier = {e["key"].split("|")[0] for e in a if e["at"] < start}
    boxes = records.asked(rs)
    if drawn != records.draw(rs, earlier):
        sys.exit("these are not the drawn trials")
    if left := [k for k in boxes if k.split("|")[0] in drawn and k not in last]:
        sys.exit(f"not finished: {len(left)} boxes of the drawn trials are empty")
    if set(last) - set(boxes) or {k.split("|")[0] for k in last} - earlier - set(drawn) or max(e["at"] for e in a + replies) > end or settled and min(e["at"] for e in settled) < end:
        sys.exit("an unknown box, or an answer given out of order")
    if any(not r["model"].startswith(records.READER["model"]) or r["trial"] not in {x["trial"] for x in rs} for r in replies):
        sys.exit("a reply is not from the AI that was asked")
    by = {}
    for r in replies:
        by.setdefault(r["trial"], []).append(r["text"])
    want = {f"{x['r']['id']}|{x['f']}" for x in records.compared(rs, last, records.by_ai(rs, by)) if x["settle"] is not None}
    if {e["key"] for e in settled} != want:
        sys.exit("the differences settled on the page are not those of records.py, or some are not settled yet")
    if {e["key"] for e in other} != {f"{t}|{r['id']}|{f}" for t, r, f, _ in kinds.disputes()}:
        sys.exit("part 2 is not finished")
    out = {records.DIR / "answers.jsonl": a, records.DIR / "settled.jsonl": settled, records.DIR / "ai.jsonl": replies, kinds.DIR / "judged.jsonl": [{"key": e["key"], "value": e["value"]} for e in other]}
    if any(p.exists() for p in out):
        sys.exit("there are answers here already")
    for p, entries in out.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries), encoding="utf-8")
    records.save(records.DIR / "drawn.json", {"trials": drawn, "at": start})
    print("Taken over. Next: start.sh finish")


if __name__ == "__main__":
    main(sys.argv[1])
