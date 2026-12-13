"""MAT-READ-4a step 2, code only: imputed $ of 3l, 3m, 3p, 3q and 3r from their token logs, at the old single-tier prices and with
Haiku's over-100k tier (llm.usd). 3r has a line per call. The others hold sums per read and stage, so the tier is read from the
average prompt of each sum. Writes reprice.md."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import llm  # noqa: E402

D = Path.home() / "organum-data" / "mat-read-3"


def old(model, u):
    return sum(u[k] * c for k, c in zip(llm.KEYS, llm.PRICE[model]))


def rows(arm):
    """(stage, model, token sum) of one round."""
    if (D / arm / "calls.jsonl").exists():
        for line in (D / arm / "calls.jsonl").read_text().splitlines():
            u = json.loads(line)
            yield u["stage"], u["model"], u
    else:
        files = [f for f in (D / arm).glob("*/*.json") if f.parent.name.startswith(("read_r", "labels_r", "with", "without"))
                 and not f.name.endswith("before_judge.json")]
        files += [f for f in [D / arm / "pass_tokens.json"] if f.exists()]
        for f in files:
            for key, u in json.loads(f.read_text()).get("tokens", {}).items():
                yield (*key.split("|"), u)
        return
    for f in (D / "3p").glob("labels_r*/2104.10991.json"):       # 3r ran from 3p's stage 1
        for key, u in json.loads(f.read_text())["tokens"].items():
            yield (*key.split("|"), u)


def main():
    out = ["# Imputed $ per round, from the token logs (MAT-READ-4a step 2)", "",
           "Stage 1 is counted where the round ran it (3p) or, for 3r, reused it. 3q and 3l reused earlier labels and are shown without it.", "",
           "| round | papers x reads | stage 2 old | stage 2 new | all old | all new |", "|---|---|---|---|---|---|"]
    for arm, what in (("3l", "2 x 2"), ("3m", "2 x 12 samples, stage 2 only"), ("3p", "2 x 2, with stage 1"), ("3q", "1 x 2"), ("3r", "1 x 2")):
        r = [x for x in rows(arm) if not (arm == "3r" and x[0] == "s1")]
        t = lambda fn, s=None: sum(fn(m, u) for st, m, u in r if s is None or st == s)
        out.append(f"| {arm} | {what} | {t(old, 's2'):.2f} | {t(llm.usd, 's2'):.2f} | {t(old):.2f} | {t(llm.usd):.2f} |")
    (HERE / "reprice.md").write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()
