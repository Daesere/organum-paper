"""Write benchmarks/frozen.json: the pre-registered setup of the real run (Fig. 1), from this checkout's code.

  python3 lock.py --draw-seed N --plant-seed M --library-dir DIR --headline-run DEV_RUN [--out ../frozen.json]

Needs the `claude` CLI on PATH (its version is pinned; ANTHROPIC_API_KEY unset), the reader's pinned
Python packages, and DIR: a checkout of the Organum tag (any run's `library/`; only its commit, toolchain
and Lean version are read, and its tag's file list must be Core alone). The headline judge is taken from
DEV_RUN's judge-headline.json and must be judge.py's HEADLINE_MODEL. The real run is a full read
(N = 60 papers, 2 frozen claims each). Refuses a draw seed any dev draw used. Makes no model call. `read.py --real` refuses to
start unless every value written here matches, from a clean checkout.
"""
import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

import judge
import llm
import read

HERE = Path(__file__).resolve().parent
BENCH = HERE.parent


def used_seeds():
    out = set()
    for f in BENCH.glob("*.json"):
        d = json.load(open(f))
        if isinstance(d, dict):
            out |= {d.get("seed"), (d.get("claims_frozen") or {}).get("seed")}
    return {x for x in out if x is not None}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--draw-seed", type=int, required=True)
    ap.add_argument("--plant-seed", type=int, required=True)
    ap.add_argument("--library-dir", required=True)
    ap.add_argument("--headline-run", required=True)
    ap.add_argument("--plant-run", default="dev6", help="the dev run of full reads the plants come from")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    ap.add_argument("--out", default=str(BENCH / "frozen.json"))
    a = ap.parse_args()
    if a.draw_seed in used_seeds() or a.plant_seed in used_seeds() or a.draw_seed == a.plant_seed:
        sys.exit(f"the seeds must be new: used so far {sorted(used_seeds())}")
    lib = Path(a.library_dir)
    start = sorted(Path(p).stem for p in subprocess.run(["git", "ls-tree", "--name-only", "HEAD", "Organum/"], cwd=lib, capture_output=True,
                                                      text=True, check=True).stdout.split())
    start = [p for p in start if p]
    if start != ["Core"]:
        sys.exit(f"the library at its tag must hold Core alone, not {start}")
    args = read.parser().parse_args(["--run", "fig1", "--papers", str(BENCH / "dev6-claims.json"), "--route", "sub",
                                     "--grow", "--full", "--real"])
    client = llm.LLM(args.route, effort=args.effort)
    setup = read.build_setup(args, lib, args.library, client, *read.reader_prompts(args.full))
    setup.pop("papers_sha256")                 # the paper list does not exist yet; its draw seed and claims are checked
    env = read.environment(lib, client.version, client.exe)
    hj = json.loads((Path(a.data) / a.headline_run / "judge-headline.json").read_text())
    headline = {"model": hj["model"], "route": "openrouter", "effort": hj["settings"]["reasoning_effort"],
                "max_tokens": judge.MAX_TOKENS, "prompt": setup["judge_prompt"]}
    if (headline["model"], headline["effort"]) != (judge.HEADLINE_MODEL, "high"):
        sys.exit(f"the headline judge is {judge.HEADLINE_MODEL} at effort high, not {headline}")
    if hj["prompt"] != setup["judge_prompt"]:
        print(f"note: {a.headline_run}'s headline verdicts are from an older judge.md ({hj['prompt'][:12]}); "
              f"the frozen prompt is {setup['judge_prompt'][:12]}", file=sys.stderr)
    frozen = {"note": "Pre-registration of the real run (Fig. 1). `read.py --real` and `plant.py --final` refuse unless this "
                      "matches, from a clean checkout. Written by reader/lock.py.",
              "setup": setup, "client": env["client"], "client_path": env["client_path"], "python": env["python"], "lean": env["lean"],
              "headline_judge": headline,
              "draw": {"seed": a.draw_seed, "n": 60, "drawn": 90},       # 90 drawn, the first 60 with a claim are read
              "claims": {"n_claims": 2, "no_claim": "skipped and replaced by the next paper of the draw"},
              "plants": {"run": a.plant_run, "seed": a.plant_seed, "n": 40, "controls": 20, "wrong_source": 10, "real": True},
              "library_start_files": start}
    Path(a.out).write_text(json.dumps(frozen, indent=1) + "\n")
    print(json.dumps(frozen, indent=1))


if __name__ == "__main__":
    main()
