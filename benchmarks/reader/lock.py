"""Write a lock: the pre-registered setup of a real run, from this checkout's code.

  Fig. 1:  python3 lock.py --draw-seed N --plant-seed M --library-dir DIR --headline-run DEV_RUN [--out ../frozen.json]
  Fig. 1b: python3 lock.py --figure 1b --draw-seed N --library-dir DIR --headline-run DEV_RUN --n 100 --drawn 150 \
               --categories cond-mat.mtrl-sci astro-ph.EP hep-ex --window 2026-12-01 2026-12-21 \
               --claim-rule numbers-or-comparisons --out ../frozen-1b.json
           (Fig. 1b reuses Fig. 1's committed plant verdicts: no --plant-seed, no plants entry; read.py --real
           --frozen ../frozen-1b.json then checks the draw's script, categories and window and the claim rule.)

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


def pins():
    """What differs from requirements.txt's pins among the packages a sub-route run imports (anthropic is the API
    route's only), as ["name: pinned X, installed Y"]. A lock is refused while any differs."""
    import importlib.metadata
    import re
    out = []
    for line in (HERE / "requirements.txt").read_text().splitlines():
        m = re.match(r"\s*([A-Za-z0-9_.-]+)==(\S+)", line)
        if not m or m[1] == "anthropic":
            continue
        try:
            have = importlib.metadata.version(m[1])
        except importlib.metadata.PackageNotFoundError:
            have = "not installed"
        if have != m[2]:
            out.append(f"{m[1]}: pinned {m[2]}, installed {have}")
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--draw-seed", type=int, required=True)
    ap.add_argument("--plant-seed", type=int, help="Fig. 1 only")
    ap.add_argument("--figure", default="1", choices=["1", "1b"])
    ap.add_argument("--n", type=int, default=60, help="papers read")
    ap.add_argument("--drawn", type=int, default=90, help="papers drawn; the first --n with a claim are read")
    ap.add_argument("--categories", nargs="*", help="Fig. 1b: the arXiv categories, in draw order")
    ap.add_argument("--window", nargs=2, help="Fig. 1b: v1 submission dates FROM TO")
    ap.add_argument("--claim-rule", default="all", help="freeze.py's --claim-rule")
    ap.add_argument("--library-dir", required=True)
    ap.add_argument("--headline-run", required=True)
    ap.add_argument("--plant-run", default="dev6", help="the dev run of full reads the plants come from")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    ap.add_argument("--out", help="default: ../frozen.json for Fig. 1, ../frozen-1b.json for Fig. 1b; never overwritten")
    a = ap.parse_args()
    a.out = a.out or str(BENCH / ("frozen.json" if a.figure == "1" else "frozen-1b.json"))
    if Path(a.out).exists():
        sys.exit(f"{a.out} exists: a lock is never overwritten")
    if a.figure == "1" and a.plant_seed is None:
        sys.exit("Fig. 1 needs --plant-seed")
    if a.figure == "1b" and not (a.categories and a.window and a.plant_seed is None):
        sys.exit("Fig. 1b needs --categories and --window, and takes no --plant-seed (it reuses Fig. 1's plants)")
    import freeze
    if a.claim_rule not in freeze.RULES:
        sys.exit(f"--claim-rule must be one of {sorted(freeze.RULES)}")
    if a.draw_seed in used_seeds() or a.plant_seed in used_seeds() or a.draw_seed == a.plant_seed:
        sys.exit(f"the seeds must be new: used so far {sorted(used_seeds())}")
    wrong = pins()
    if wrong:
        sys.exit("requirements.txt's pins are not what this Python has (python3 -m pip install --user -r requirements.txt): "
                 + "; ".join(wrong))
    lib = Path(a.library_dir)
    start = sorted(Path(p).stem for p in subprocess.run(["git", "ls-tree", "--name-only", "HEAD", "Organum/"], cwd=lib, capture_output=True,
                                                      text=True, check=True).stdout.split())
    start = [p for p in start if p]
    if start != ["Core"]:
        sys.exit(f"the library at its tag must hold Core alone, not {start}")
    args = read.parser().parse_args(["--run", "fig1", "--papers", str(BENCH / "dev6-claims.json"), "--route", "sub",
                                     "--grow", "--full", "--real"] + (["--join", "both"] if a.figure == "1b" else []))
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
    draw = {"seed": a.draw_seed, "n": a.n, "drawn": a.drawn}      # drawn papers; the first n with a claim are read
    if a.figure == "1b":
        draw.update({"script": "draw_arxiv.py", "categories": a.categories, "window": a.window})
    frozen = {"note": f"Pre-registration of the real run (Fig. {a.figure}). `read.py --real` refuses unless this "
                      "matches, from a clean checkout. Written by reader/lock.py.",
              "setup": setup, "client": env["client"], "client_path": env["client_path"], "python": env["python"], "lean": env["lean"],
              "headline_judge": headline,
              "draw": draw,
              "claims": {"n_claims": 2, "no_claim": "skipped and replaced by the next paper of the draw",
                         **({"rule": a.claim_rule, "rule_text": freeze.RULE_TEXT[a.claim_rule]} if a.claim_rule != "all" else {})},
              **({"acceptance": "A scored claim is accepted when its file compiled, it has a theorem, and both the gate "
                                "judge and the headline judge pass it; a file joins the library when all its scored claims "
                                "are accepted (read.py --join both). Headline: precision of accepted claims from the blind "
                                "audit (audit-fig1b/protocol.md), beside coverage.",
                  "audit_protocol_sha256": __import__("hashlib").sha256((BENCH / "audit-fig1b" / "protocol.md").read_bytes()).hexdigest(),
                  "refusals": "A refused call is the paper's outcome (scores 0), never retried. On route sub, Claude Code is "
                              "run with switchModelsOnFlag false, so a request its safety classifiers flag is refused "
                              "instead of re-run on a fallback model. Fig. 1 differs: there the CLI's default switched 3 of "
                              "85 reader calls to Opus 5 in part. Any call served by another model stops the run."}
                 if a.figure == "1b" else {}),
              **({"plants": {"run": a.plant_run, "seed": a.plant_seed, "n": 40, "controls": 20, "wrong_source": 10, "real": True}}
                 if a.figure == "1" else
                 {"plants_reused": "Fig. 1's committed plant verdicts (frozen.json plants, benchmarks/runs/dev6)"}),
              "library_start_files": start,
              "library_note": "--library-dir only pins the library's version (its commit, toolchain and Lean); its tag must "
                              "hold Core alone. The real run clones Organum at that tag into its own folder and starts "
                              "from Core alone (read.py checks library_start_files), so no dev file enters it."}
    Path(a.out).write_text(json.dumps(frozen, indent=1) + "\n")
    print(json.dumps(frozen, indent=1))


if __name__ == "__main__":
    main()
