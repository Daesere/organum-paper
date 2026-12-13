"""MAT-READ-5a, code only: a stage-2 answer's word as a library word, "none", or "new:<name>"; and the numbers of 4d that stage-2
samples disagree on."""
import json
import re
from pathlib import Path

DATA = Path.home() / "organum-data" / "mat-read-5" / "5a"
SLOTS = ("subject", "property", "conditions", "method")
SAMPLED = ("method", "conditions")            # the slots the three block samples of a read decide; subject and property are asked once
EMPTY = {"", "none", "punit", "unstated", "null", "n/a"}


def load():
    return json.loads((DATA / "stage2_4d.json").read_text())


def resolver(words: dict, retired: dict):
    """A raw answer -> the library word it names (a constructor or field after the word is cut, a unique short name is completed, a
    retired word is its earliest word), "none" for an empty slot, else "new:<name>"."""
    short = {}
    for q in words:
        short.setdefault(q.split(".")[-1], []).append(q)

    def one(x) -> str:
        s = str(x if x is not None else "").strip()
        if s.lower() in EMPTY:
            return "none"
        if not s.startswith("new:"):
            for tok in re.findall(r"[\w']+(?:\.[\w']+)*", s):
                parts = tok.split(".")
                for n in range(len(parts), 0, -1):
                    q = ".".join(parts[:n])
                    hit = q if q in words else short[q][0] if n == 1 and len(short.get(q, [])) == 1 else None
                    if hit:
                        return retired.get(hit, hit)
        return "new:" + s.removeprefix("new:").strip()
    return one


def answers(data: dict) -> dict:
    """{(paper, number): {slot: [values]}} over 4d's two reads: subject and property from the two final answers, method and
    conditions from the six block samples; plus "final": the two final answers of every slot."""
    res = resolver(data["words"], data["retired"])
    out = {}
    for key, read in data["reads"].items():
        k = key.split("/")[0]
        for x, it in read["items"].items():
            a = out.setdefault((k, x), {s: [] for s in SLOTS} | {"final": {s: [] for s in SLOTS}, "table": it["table"], "reads": {}, "roles": []})
            a["reads"][key.split("/")[1]] = it
            a["roles"].append(it["role"].strip().lower())
            for s in SLOTS:
                a["final"][s].append(res(it["final"][s]))
                a[s] += [res(w.get(s)) for w in it["samples"]] if s in SAMPLED else [res(it["final"][s])]
    return out


def split_slots(a: dict) -> list[str]:
    return [s for s in SLOTS if len(set(a[s])) > 1]
