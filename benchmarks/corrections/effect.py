"""Could a submitted file have changed a statement we report? Scans what each result was made from.
Fig. 1 files are scanned for the constructs only; no verdict is read.    python effect.py WS OUT.json"""
import collections, glob, json, re, sys
from pathlib import Path

import demo

PAT = {"instance": r"(?<![\w.'])instance(?![\w'])", "notation or macro": r"(?<![\w.'])(notation|infixl?|infixr|prefix|postfix|macro|macro_rules|syntax|elab|elab_rules)(?![\w'])",
       "attribute": r"@\[|(?<![\w.'])attribute(?![\w'])", "command after the start of a line": r"(?m)^[ \t]*[^\s#][^\n]*(?<![\w#])#[a-z]",
       "command": r"(?m)^\s*#[a-z]", "indented or odd import": r"(?m)^(?!import ).*(?<![\w.'])import(?![\w'])", "option": r"(?<![\w.'])set_option(?![\w'])",
       "export": r"(?<![\w.'])export(?![\w'])", "reads a file": r"include_str|include_bytes"}
sys.path.insert(0, str(demo.CORE / "scripts"))
from check import code_only  # noqa: E402


def scan(files):
    c, where = collections.Counter(), collections.defaultdict(list)
    for name, text in files:
        code = code_only(text)
        for k, p in PAT.items():
            if re.search(p, code):
                c[k] += 1
                where[k].append(name)
    return {"files": len(files), "with": dict(c), "where": {k: v[:12] for k, v in where.items()}}


ws, out = Path(sys.argv[1]), sys.argv[2]
own = [(p.name, p.read_text()) for p in sorted(ws.glob("Organum/*.lean")) if re.match(r"Decisions|Trials|Fix", p.name)]
own += [(p.name, p.read_text()) for p in sorted(ws.glob("again*.lean")) + sorted(ws.glob("refute_*.lean"))]
D, S = demo.saved()
strings = [i for x, a in S for q in a for i in (q["keep"] if "keep" in q else [q["pick"]] if "pick" in q else [])]
ids = set(D["arms"])
R = {"342 re-proofs, 118 lost, 118 refuted": scan(own),
     "locked Haiku run": {"what the model supplied": "answers only, as JSON; the harness puts each one in the statement as a quoted string",
                          "accepted answer strings": len(strings), "not an exact record id": sum(i not in ids for i in strings)}}
fig1 = [p for p in glob.glob(str(demo.HERE.parent / "runs" / "fig1" / "**" / "*.lean"), recursive=True)]
R["Fig. 1 files"] = scan([(p.split("fig1/")[1], Path(p).read_text()) for p in fig1])
names = collections.defaultdict(set)
Path(out).write_text(json.dumps(R, indent=1))
print(json.dumps(R, indent=1)[:5000])
