"""How the Fig. 1b run went, without any of its decisions.

  python3 run_status.py --run ~/organum-data/reader/fig1b [--log ~/organum-data/reader/fig1b.log]
      [--supervisor /mnt/c/Users/thoma/fig1b/fig1b-supervisor.log]

Prints papers finished, refusals, papers outside the frame, stops and their causes, calls cut short by a crash and asked
again, calls served by another model, imputed subscription cost, OpenRouter spend, the launches with their start and
end times, and every error line. It reads result.json only for "status" when that is "refused" or "outside frame" and for
cost; it never prints a judge's verdict, a pass or accepted count, whether a file compiled, or which papers joined.
"""
import argparse
import json
import re
from pathlib import Path

SHOWN = {"refused", "outside frame"}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--log")
    ap.add_argument("--supervisor")
    a = ap.parse_args()
    run = Path(a.run).expanduser()
    res = [json.loads(f.read_text()) for f in sorted(run.glob("papers/*/result.json"))]
    papers = json.loads((run / "manifest.json").read_text())
    n = len(list(run.glob("papers/*")))
    print(f"papers finished: {len(res)} of {n}")
    for s in sorted(SHOWN):
        print(f"{s}: {sum(r.get('status') == s for r in res)}")
    print(f"calls cut short by a crash and asked again: {sum(len(r.get('interrupted_calls') or []) for r in res)}")
    mm = run / "served-mismatch.jsonl"
    print(f"calls served by another model: {len(mm.read_text().splitlines()) if mm.exists() else 0}")
    print(f"imputed subscription cost (API prices): ${sum(c['usd'] for r in res for c in r['calls'] if c['name'] != 'headline'):.2f}")
    calls = [json.loads(f.read_text()) for f in run.glob("papers/*/headline-call-*.json")]
    print(f"OpenRouter spend: ${sum(c['usage'].get('cost', 0) for c in calls):.2f} over {len(calls)} calls")
    print("sessions (start, client, Lean):")
    for s in papers["sessions"]:
        print(f"  {s['started']}  {s['client']}  {s['lean'].splitlines()[0] if s['lean'] else ''}")
    if a.log:
        lines = Path(a.log).expanduser().read_text(errors="replace").splitlines()
        keep = re.compile(r" launch$|read\.py exited|usage limit|Stopped|error |Traceback|Error:|^library:")
        print("log (launches, exits, stops, errors):")
        for l in lines:
            if keep.search(l):
                print("  " + l[:300])
    if a.supervisor:
        print("supervisor log:")
        for l in Path(a.supervisor).read_text(errors="replace").splitlines():
            print("  " + l)


if __name__ == "__main__":
    main()
