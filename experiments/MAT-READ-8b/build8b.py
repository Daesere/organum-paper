"""MAT-READ-8b step 1, code only: 7a's cache layout from 8a's prompts. System = spec, format, core, library (identical for both papers);
paper in its own block; tail = 8a's scope text + one general rule. Dry count: the two system texts are byte-identical, so paper 2 can
read paper 1's library cache; sizes in estimated tokens (chars/3.1, from 6a: 1.35M chars = 616k tokens... see print).
  python3 -u build8b.py"""
import hashlib
import json
from pathlib import Path

DATA8A = Path.home() / "organum-data" / "mat-read-8a"
OUT = Path.home() / "organum-data" / "mat-read-8b"
FIX = ("\n\nOne rule for everything you write: State each claim only as strongly as the paper's numbers support; copy values with their "
       "sign and qualifiers exactly as written ('close to 4' stays approximate).\n")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    old = json.loads((DATA8A / "prompts.json").read_text())
    out = []
    for x in old:
        i = x["head"].index("\n\n## The paper (arXiv")
        out.append({"key": x["key"], "paper": x["paper"], "system": x["head"][:i], "block": x["head"][i + 2:], "tail": x["tail"] + FIX})
    h = [hashlib.sha256(x["system"].encode()).hexdigest()[:16] for x in out]
    assert h[0] == h[1], "system texts differ: paper 2 cannot read paper 1's cache"
    for x in out:
        print(x["key"], "system chars", len(x["system"]), "paper block chars", len(x["block"]), "tail chars", len(x["tail"]))
    print("system sha256", h[0], "identical for both papers; 6a measured 616,566 tokens for P1's whole prompt (1.345M chars)")
    (OUT / "prompts.json").write_text(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
