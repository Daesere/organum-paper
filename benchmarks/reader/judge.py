"""A model judges compiled files for faithfulness (judge.md). In a --grow run, read.py calls
judge_file as the gate: a file joins the library only if it passes. The paper's faithfulness
headline is the human audit (targets items 15-16), never these scores; the judge's agreement
with the auditors is reported beside it.

  python3 judge.py --run NAME --route sub|api [--model claude-sonnet-5-5] [--jobs 4]

Judges every compiled file of a run that has no judge.json yet (papers/<id>/judge.json).
"""
import argparse
import concurrent.futures
import json
import sys
from pathlib import Path

import llm

HERE = Path(__file__).resolve().parent
PROMPT = HERE / "judge.md"


def judge_file(client, model, paper_text, claim, lean):
    """The judge sees the paper, the claim and the final file: never the reader's notes."""
    user = f"## The paper\n\n{paper_text}\n\n## The claim\n\n{claim}\n\n## The file\n\n```lean\n{lean}\n```"
    text, usage = client.call(model, PROMPT.read_text(), [{"role": "user", "content": user}])
    try:
        verdict = llm.parse_json(text)
    except ValueError:
        verdict = None
    return {"model": model, "verdict": verdict, "passes": passes(verdict), "text": text, "usage": usage,
            "usd": llm.usd(model, usage)}


def passes(v):
    """Every record faithful, the theorem faithful, no paper value outside a record."""
    try:
        return (all(r["faithful"] is True for r in v["records"]) and v["theorem"]["faithful"] is True
                and not v.get("outside_records"))
    except (TypeError, KeyError):
        return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--route", choices=["sub", "api"], required=True)
    ap.add_argument("--model", default="claude-sonnet-5-5")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    data = Path(a.data) / a.run
    model = llm.LLM(a.route, effort=a.effort)

    def one(d):
        r = json.loads((d / "result.json").read_text())
        out = d / "judge.json"
        if out.exists() or not (d / f"{r['key']}.lean").exists():
            return None
        j = judge_file(model, a.model, (d / "text.txt").read_text(), r["claim"], (d / (r["key"] + ".lean")).read_text())
        out.write_text(json.dumps(j, indent=1))
        return d.name

    dirs = sorted(p for p in (data / "papers").iterdir() if (p / "result.json").exists())
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for f in concurrent.futures.as_completed([ex.submit(one, d) for d in dirs]):
            try:
                if f.result():
                    print("judged", f.result(), flush=True)
            except llm.UsageLimit as e:
                sys.exit(f"usage limit ({e}); run the same command later")


if __name__ == "__main__":
    main()
