"""MAT-READ-8c step 3a, code only: per-paper prompts on the retrieved library. System = spec, format, core, unit words (as in 8b), then the
chosen words' index lines and definitions. Paper block and tail as 8b (tail with the one rule); B2/C2 tail adds the claim-listing step.
  python3 -I build8c.py"""
import json
import re

import retrieve8c as R

LIST = ("\n\nFirst list every load-bearing claim in the abstract and conclusion, as a numbered Lean comment at the top of your Lean file, "
        "then formalise each one.\n")


def main():
    pr = json.loads((R.P8B / "prompts.json").read_text())
    words, _, _ = R.parse(pr[0]["system"])
    got = json.loads((R.OUT / "retrieved.json").read_text())
    s = pr[0]["system"]
    i, j = s.index("## The library index"), s.index("## The definition of every")
    index_lines = [l for l in s[i:j].splitlines() if l.startswith("Reading.")]
    ents = [e for e in re.split(r"(?m)^(?=-- \S+: write it in full)", s[j:]) if e.startswith("-- ")]
    out = []
    for x in pr:
        keep = set(got[x["key"]])
        idx = [l for l in index_lines if l.split(" | ")[1] in keep]
        dfs = [e.rstrip() for e in ents if e[3:].split(":")[0] in keep]
        system = (s[:i] + "## The library index (module | name | kind [fills slot] | type | documentation | fields)\n\n"
                  "The words below are those chosen for this paper from the library; `import Reading.All6a` gives them all.\n\n<index>\n"
                  + "\n".join(idx) + "\n</index>\n\n## The definition of every word of the index (Lean)\n\n" + "\n\n".join(dfs) + "\n")
        out.append({**x, "system": system, "tail_list": x["tail"] + LIST})
        print(x["key"], "words", len(keep), "system chars", len(system), "est tokens", round(len(system) / R.CPT), "paper block est tokens", round(len(x["block"]) / R.CPT))
    (R.OUT / "prompts.json").write_text(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
