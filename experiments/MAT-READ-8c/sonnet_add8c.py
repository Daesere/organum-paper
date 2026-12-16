"""MAT-READ-8c step 1b: one Sonnet call per paper sees the index (no definitions), the code-retrieved names, the abstract and conclusion,
and names library words still missing. Then closure again, recall, sizes.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u sonnet_add8c.py"""
import json
import os
import re
import sys
from pathlib import Path

import lib8c
import retrieve8c as R
from organum_harness import llm

SYS = """You choose library words for a paper that is about to be formalised in Lean. Below is the library index: one line per word (module | name | kind [fills slot] | type | meaning | fields). You will be given a paper's abstract and conclusion and the names already chosen. Reply with one JSON list of further word names from the index (exact names, as in the second column) that the formalisation of the paper's abstract and conclusion claims, and the observations those claims rest on, will need: subjects, properties, conditions, methods, sources and measured-quantity words. Prefer the general words the library has over new ones. Reply with the JSON list and nothing else."""


def main():
    pr = json.loads((R.P8B / "prompts.json").read_text())
    words, _, _ = R.parse(pr[0]["system"])
    i, j = pr[0]["system"].index("## The library index"), pr[0]["system"].index("## The definition of every")
    system = SYS + "\n\n" + pr[0]["system"][i:j]
    code = json.loads((R.OUT / "retrieved_code.json").read_text())
    ab = json.loads((Path.home() / "organum-data" / "mat-read-8a" / "prompts.json").read_text())
    final = {}
    for x, a in zip(pr, ab):
        user = f"## Already chosen\n{', '.join(code[x['key']])}\n\n<abstract>\n{a['abstract']}\n</abstract>\n\n<conclusion>\n{a['conclusion']}\n</conclusion>\n"
        r = lib8c.call("R", f"{x['key']}.add", llm.SONNET, system, None, user, reserve=0.5)["result"]
        add = {n for n in llm.parse_json(r) if n in words}
        got = R.closure(words, set(code[x["key"]]) | add)
        lean = (R.P8B / "A2" / f"{x['key']}.lean").read_text()
        u = R.used(words, lean)
        print(x["key"], "sonnet added", len(add), "valid names;", "retrieved", R.size(words, got), f"| recall {len(u & got) / len(u):.0%} ({len(u & got)} of {len(u)})", "| missed", sorted(u - got)[:10])
        final[x["key"]] = sorted(got)
    (R.OUT / "retrieved.json").write_text(json.dumps(final))


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ:
        sys.exit(__doc__)
    main()
