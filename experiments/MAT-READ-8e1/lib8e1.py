"""MAT-READ-8e1 shared: 8e0's caller and compiler with 8e1's ledger and ceiling; 8e0's blocks, claims and reader code, read only."""
import json, re, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "MAT-READ-8e0"))
import lib8e  # noqa: E402
import run6a  # noqa: E402
from organum_harness import llm  # noqa: E402

D0 = Path.home() / "organum-data" / "mat-read-8e0"
OUT = Path.home() / "organum-data" / "mat-read-8e1"
OUT.mkdir(parents=True, exist_ok=True)
lib8e.OUT, lib8e.CEILING = OUT, 12.0
PAPERS = ["P1", "2104.11431", "2102.02401", "2106.01829"]
READERS = {"A": "A.json", "G": "GPT/result.json", "S": "SB/result.json"}
MODEL = {"A": llm.OPUS, "S": llm.SONNET}
CLAIMNAME = {"A": "claimA", "G": "claimB", "S": "claimB"}


def d0(p): return D0 if p == "P1" else D0 / "papers" / p


def d1(p):
    lib8e.PAPER = p
    return lib8e.pdir()


def claims(p):
    if p == "P1":
        x = json.loads((D0 / "claims.json").read_text())["papers"]["P1"]
    else:
        x = json.loads((D0 / "claims2.json").read_text())["papers"][p]
    return [(f"C{n}", x["sentences"][n - 1]) for n in x["drawn"]]


def old(p, r): return json.loads((d0(p) / READERS[r]).read_text())


def compile_(src):
    """(ok, output, timed out)"""
    import subprocess
    try:
        ok, out, _ = lib8e.compile_(src)
        return ok, out, False
    except subprocess.TimeoutExpired:
        return False, "timed out", True


def noproofs(c):
    c = re.sub(r"(?m)^set_option [^\n]* in[ \t]*$\n?", "", c)
    return re.sub(r"(?ms)^theorem\b.*?(?=^(?:def|abbrev|theorem|structure|inductive|namespace|end|/-|set_option)|\Z)", "", c)


def nocomments(c):
    return re.sub(r"--[^\n]*", "", re.sub(r"(?s)/-.*?-/", "", c))


def banned(c):
    return re.findall(r"\b(sorry|axiom|native_decide)\b", nocomments(c))


def wrap(tag, codes):
    """codes: {claim: lean}; each claim's namespace goes inside <tag>x and opens the block's namespace"""
    out = []
    for c in codes.values():
        c = re.sub(r"(?m)^(namespace (C\d+))[ \t]*$", r"\1\nopen _root_.\2", c)
        out += [l for l in c.splitlines() if not l.startswith("import ")]
    return f"\nnamespace {tag}x\n" + "\n".join(out) + f"\nend {tag}x\n"


def openrouter(messages, p, step, name):
    """GPT through OpenRouter; 8e1's own $1 ceiling"""
    import os, urllib.request, urllib.error
    D = d1(p) / step; D.mkdir(exist_ok=True)
    f = D / f"gpt{name}.json"
    if not f.exists():
        if router_spent() >= 0.8: sys.exit(f"STOPPED OpenRouter ceiling: {router_spent():.2f}")
        body = json.dumps({"model": "openai/gpt-6.1-terra", "max_tokens": 24000, "usage": {"include": True}, "messages": messages}).encode()
        req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
            "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "User-Agent": "organum-reader/1"})
        try:
            j = json.loads(urllib.request.urlopen(req, timeout=1800).read())
        except urllib.error.HTTPError as e:
            sys.exit(f"OpenRouter refused: HTTP {e.code} {e.read()[:500]!r}")
        if "choices" not in j: sys.exit("no choices: " + json.dumps(j)[:500])
        f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
        print("GPT", p, step, name, j.get("usage", {}).get("cost"), j["choices"][0].get("finish_reason"), flush=True)
    return json.loads(f.read_text())["choices"][0]["message"]["content"]


def router_spent():
    return sum((json.loads(f.read_text()).get("usage") or {}).get("cost") or 0 for f in OUT.glob("**/gpt*.json"))
