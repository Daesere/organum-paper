"""MAT-READ-8a step 1, code only: the load-bearing-scope prompts. Same head (spec, format, library, paper) as MAT-READ-6a's, so the
library state is the baseline's; only the tail changes. Rule-7 check: abstract and conclusion are found in each paper's text.
  python3 -u build8a.py        writes ~/organum-data/mat-read-8a/prompts.json"""
import json
import re
from pathlib import Path

DATA6 = Path.home() / "organum-data" / "mat-read-5"
OUT = Path.home() / "organum-data" / "mat-read-8a"

TAIL = """## The part of the paper to formalise

Formalise only the claims the paper states in its abstract and in its conclusion, and the observations those claims rest on: the values,
orderings or statements in the paper (its own or cited) from which each claim follows. Do not read or record every number: record a number
only if one of these claims rests on it. Leave everything else out, and list what you leave out as one entry per group in "not_recorded".

<abstract>
%s
</abstract>

<conclusion>
%s
</conclusion>
"""


def parts(k: str, t: str) -> tuple[str, str]:
    if k == "2104.10991":
        a = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", t, re.S).group(1)
        i = t.index("\\section{SUMMARY AND CONCLUDING REMARKS}")
        c = t[i:t.index("\\section", i + 20) if "\\section" in t[i + 20:] else t.index("% ---- the reference list")]
    else:
        i = t.index("Beginning with the")
        a = t[i:t.index("1. INTRO", i)]
        j = t.index("In summary, this perspective")
        c = t[j:t.index("Acknowledgements.", j)]
    return a.strip(), c.strip()


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    old = json.loads((DATA6 / "6a" / "prompts.json").read_text())
    out = []
    for k in ("2104.10991", "2103.17110"):
        head = next(x["head"] for x in old if x["paper"] == k)
        t = re.search(r"<paper>\n(.*?)\n</paper>", head, re.S).group(1)
        a, c = parts(k, t)
        assert len(a) > 500 and len(c) > 500, (k, len(a), len(c))
        out.append({"key": "P1" if k == "2104.10991" else "P2", "paper": k, "head": head, "tail": TAIL % (a, c), "abstract": a, "conclusion": c})
        print(k, "abstract chars", len(a), "conclusion chars", len(c))
    (OUT / "prompts.json").write_text(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
