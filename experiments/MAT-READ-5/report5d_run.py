"""MAT-READ-5d step 4: the trimmed arm (A3T) beside 5c's A3, both under 5d's scorer and sets: shares by slot, calls, output tokens per
call, imputed $, and what the replies held."""
import collections
import json
from pathlib import Path

from organum_harness.llm import PRICE, SONNET, parse_json
from report5d import parts
from score5a import score
from words5a import SLOTS

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
ARMS = {"A3": ("5c", "answers5c.json"), "A3T": ("5d", "answers5d.json")}


def main():
    answers = {a: json.loads((HERE / f).read_text())[a] for a, (_, f) in ARMS.items()}
    for p, b in parts(json.loads((HERE / "bench5c.json").read_text())).items():
        for a, samples in answers.items():
            s = score(b, samples)
            print(f"| {p} | {a} | " + " | ".join("{acceptable:.0%} / {agreement:.0%} / {none:.0%}".format(**s[q]) for q in SLOTS)
                  + f" | {sum(s[q]['acceptable'] for q in SLOTS) / 4:.1%} |", "missing", sum(s[q]["missing"] for q in SLOTS))
        for a, samples in answers.items():
            print("   by sample", a, [{q: f"{score(b, [x])[q]['acceptable']:.0%}" for q in SLOTS} for x in samples])
    for a, (round_, _) in ARMS.items():
        runs = [json.loads(x.read_text()) for x in sorted((DATA / round_).glob(f"{a}_*.json"))]
        t = collections.Counter()
        for r in runs:
            for v in r["tokens"].values():
                t.update(v)
        replies = [x for x in map(json.loads, (DATA / round_ / "replies.jsonl").open()) if x["arm"] == a]
        keys = collections.Counter()
        for x in replies:
            o = parse_json(x["reply"])
            for kind in ("blocks", "numbers"):
                keys.update(f"{kind}.{k}" for e in o.get(kind) or [] if isinstance(e, dict) for k in e)
        print(a, f"runs {len(runs)} calls {t['calls']} output {t['output_tokens']} per call {t['output_tokens'] / t['calls']:.0f}",
              f"usd {sum(r['usd'] for r in runs):.2f} output usd {t['output_tokens'] * PRICE[SONNET][1]:.2f}",
              f"cache write {t['cache_write_tokens']} read {t['cache_read_tokens']} reply chars {sum(len(x['reply']) for x in replies)}")
        print("  ", {k: keys[k] for k in ("numbers.alternatives", "blocks.numbers", "blocks.note", "numbers.what", "numbers.item")})


if __name__ == "__main__":
    main()
