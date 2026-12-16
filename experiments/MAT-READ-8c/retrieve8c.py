"""MAT-READ-8c step 1-2, code first: an index of the library's words, per-paper retrieval (name/title phrase in the paper text, then the full
dependency closure), the recall of A2's (8b) words, and token sizes. No model call here.
  python3 -I retrieve8c.py            writes ~/organum-data/mat-read-8c/{words.json,retrieved_code.json}"""
import json
import re
from pathlib import Path

P8B = Path.home() / "organum-data" / "mat-read-8b"
OUT = Path.home() / "organum-data" / "mat-read-8c"
CPT = 2.2        # characters per token, from 6a: 1.345M characters were 616,566 tokens


def parse(system: str):
    i, j = system.index("## The library index"), system.index("## The definition of every")
    words = {}
    for ln in system[i:j].splitlines():
        if not ln.startswith("Reading."):
            continue
        mod, name, kind, typ, doc, *rest = ln.split(" | ")
        slot = re.search(r"\[fills (\w+)\]", kind)
        words[name] = {"name": name, "module": mod, "kind": kind.split()[0], "slot": slot.group(1) if slot else "", "type": typ,
                       "meaning": doc, "fields": " | ".join(rest)}
    ents = [e for e in re.split(r"(?m)^(?=-- \S+: write it in full)", system[j:]) if e.startswith("-- ")]
    for e in ents:
        words[e[3:].split(":")[0]]["def"] = e
    names = set(words)
    for n, w in words.items():
        ns = n.rsplit(".", 1)[0] if "." in n else ""
        deps = set()
        for t in re.findall(r"[A-Za-z_][\w.']*", w["def"].split("\n", 1)[1] if "\n" in w["def"] else ""):
            for c in (t, f"{ns}.{t}" if ns else t):
                if c in names and c != n:
                    deps.add(c)
                    break
        w["deps"] = sorted(deps)
    return words, system[:i], system[i:j].split("<index>")[0]


def norm(s: str) -> str:
    s = re.sub(r"\\(?:textbf|textit|emph|mathrm|text|rm)\s*\{([^}]*)\}", r"\1", s)
    s = re.sub(r"\\[A-Za-z]+\*?", " ", s)
    s = re.sub(r"[\s~{}$_^\\\-–—‐]+", " ", s.lower())
    return " " + s + " "


def phrases(w: dict) -> set:
    n = w["name"].rsplit(".", 1)[-1]
    out = set()
    parts = re.findall(r"[A-Z]+(?![a-z])|[A-Z]?[a-z]+|\d+", n)
    if parts:
        out.add(" ".join(p.lower() for p in parts))
    m = re.match(r"\*\*(.+?)\.?\*\*", w["meaning"])
    if m:
        out.add(norm(m.group(1)).strip())
    return {p for p in out if len(p) >= 6 and p not in ("method", "source", "conditions", "value", "record", "observation")}


def retrieve(words: dict, text: str) -> set:
    t = norm(text)
    hit = {n for n, w in words.items() if any(" " + p + " " in t or " " + p + "s " in t for p in phrases(w))}
    return closure(words, hit)


def closure(words: dict, hit: set) -> set:
    todo, seen = list(hit), set(hit)
    while todo:
        for d in words[todo.pop()]["deps"]:
            if d not in seen:
                seen.add(d)
                todo.append(d)
    return seen


def used(words: dict, lean: str) -> set:
    toks = set(re.findall(r"[A-Za-z_][\w.']*", lean))
    opens = set(re.findall(r"(?m)^\s*open\s+([^\n]+)", lean)) | set(re.findall(r"(?m)^namespace\s+(\S+)", lean))
    ops = {o for line in opens for o in line.replace("in", " ").split()}
    out = set()
    for n in words:
        if n in toks:
            out.add(n)
        elif "." in n:
            ns, short = n.rsplit(".", 1)
            if ns in ops and short in toks:
                out.add(n)
    return out


def size(words: dict, keep: set) -> dict:
    d = sum(len(words[n]["def"]) for n in keep)
    x = sum(len(f"{w['module']} | {n} | {w['kind']} | {w['type']} | {w['meaning']} | {w['fields']}") + 1 for n, w in words.items() if n in keep)
    return {"words": len(keep), "index_chars": x, "def_chars": d, "tokens_est": round((x + d) / CPT)}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    pr = json.loads((P8B / "prompts.json").read_text())
    words, _, _ = parse(pr[0]["system"])
    (OUT / "words.json").write_text(json.dumps({n: {k: v for k, v in w.items() if k != "def"} | {"def_chars": len(w["def"])} for n, w in words.items()}, ensure_ascii=False))
    print("words", len(words), "all: ", size(words, set(words)))
    res = {}
    for x in pr:
        text = x["block"]
        got = retrieve(words, text)
        lean = (P8B / "A2" / f"{x['key']}.lean").read_text()
        u = used(words, lean)
        inn = u & got
        res[x["key"]] = sorted(got)
        print(x["key"], "retrieved", size(words, got), "| words used by A2:", len(u), "retrieved:", len(inn), f"recall {len(inn) / max(1, len(u)):.0%}",
              "| missed:", sorted(u - got)[:12])
    (OUT / "retrieved_code.json").write_text(json.dumps(res))


if __name__ == "__main__":
    main()
