"""Dev only: a model judges each compiled file for faithfulness (judge.md). The real run's
faithfulness is the human audit (targets items 15-16), not this.

  python3 judge.py --run NAME --route sub|api [--model claude-sonnet-5-5] [--jobs 4]

Writes papers/<id>/judge.json; a saved judgement is not asked again.
"""
import argparse
import concurrent.futures
import json
import sys
from pathlib import Path

import llm

HERE = Path(__file__).resolve().parent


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
    if json.loads((data / "manifest.json").read_text())["setup"]["real"]:
        sys.exit("judge.py is for dev runs; the real run is audited by people")
    system, model = (HERE / "judge.md").read_text(), llm.LLM(a.route, effort=a.effort)

    def one(d):
        r = json.loads((d / "result.json").read_text())
        out = d / "judge.json"
        if out.exists() or not (d / f"{r['key']}.lean").exists():
            return None
        user = (f"## The paper\n\n{(d / 'text.txt').read_text()}\n\n## The claim\n\n{r['claim']}\n\n"
                f"## The file\n\n```lean\n{(d / (r['key'] + '.lean')).read_text()}\n```")
        text, usage = model.call(a.model, system, [{"role": "user", "content": user}])
        try:
            verdict = llm.parse_json(text)
        except ValueError:
            verdict = None
        out.write_text(json.dumps({"model": a.model, "verdict": verdict, "text": text, "usage": usage,
                                   "usd": llm.usd(a.model, usage)}, indent=1))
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
