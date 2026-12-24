"""Cut an export of a page with several sets into one file for each set, as each set's score.py reads them.

  python3 split.py organum-audits-answers-....json [--out DIR]        writes DIR/<set id>.json

It copies the answers and reads nothing else, so it can be run at any time. Scoring waits until every answer is in.
"""
import argparse
import json
from pathlib import Path


def split(export):
    """{set id: that set's export}. An export of a single set is returned as it is."""
    sets = export["sets"] if "sets" in export else [export]
    out = {s["set"]: s for s in sets}
    if len(out) != len(sets):
        raise SystemExit("two sets have the same id")
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("export", type=Path)
    ap.add_argument("--out", type=Path, default=Path("."))
    a = ap.parse_args()
    a.out.mkdir(parents=True, exist_ok=True)
    for name, s in split(json.loads(a.export.read_text(encoding="utf-8"))).items():
        f = a.out / f"{name}.json"
        f.write_text(json.dumps(s, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"{f}: {len(s['answers'])} answers")


if __name__ == "__main__":
    main()
