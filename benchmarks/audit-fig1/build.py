"""Draw the author-audit sample of Fig. 1 and gather what each item shows (protocol.md).

  python3 build.py            writes set/items.json and set/examples.json (needs accounts.json for the plain accounts)
  python3 build.py --dump F   writes the Lean of every item to F, to write the accounts from

Verdicts are read only to put claims in their strata. Nothing written or printed says which stratum an item is in.
"""
import argparse
import json
import random
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
BENCH = HERE.parent
RUN = BENCH / "runs" / "fig1"
SEED = "20261222"
SAMPLE = {"both pass": 5, "neither passes": 9}        # agreements; the disagreements are all taken
IDENT = re.compile(r"[A-Za-z_«][\w'».]*|\.[A-Za-z_][\w']*")
START = re.compile(r"^(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|partial)\s+)*"
                   r"(def|abbrev|structure|inductive|theorem|lemma|instance|class|opaque)\b\s*([^\s:({\[]*)")


def norm(s):
    return " ".join(str(s).split())


def load(f):
    return json.loads(f.read_text())


def judged():
    """Every frozen claim of the run: {paper, pos, entry, gate, headline}; a judge is None where there is no file to judge."""
    out = []
    for d in sorted((RUN / "papers").iterdir()):
        r = load(d / "result.json")
        test = {p["id"]: p for p in load(BENCH / "test.json")["papers"]}[r["id"]]
        if r["status"] == "outside frame":
            continue
        js = {}
        for who, name in (("gate", "judge.json"), ("headline", "judge-headline.json")):
            js[who] = {norm(c["claim"]): c for c in load(d / name)["claims"]} if (d / name).exists() else {}
        cmap = {norm(e["claim"]): e for e in r.get("claim_map") or []}
        for pos, c in enumerate(test["claims"]):
            out.append({"paper": r["id"], "pos": pos, "claim": c, "entry": cmap.get(norm(c)), "result": r, "test": test,
                        "gate": js["gate"].get(norm(c)), "headline": js["headline"].get(norm(c))})
    return out


def stratum(x):
    if not (x["gate"] and x["headline"] and x["gate"]["verdict"] and x["headline"]["verdict"]):
        return "no file"
    g, h = x["gate"]["passes"], x["headline"]["passes"]
    return {(1, 0): "gate only", (0, 1): "headline only", (1, 1): "both pass", (0, 0): "neither passes"}[(int(g), int(h))]


def draw(claims):
    strata = {}
    for x in sorted(claims, key=lambda x: (x["paper"], x["pos"])):
        strata.setdefault(stratum(x), []).append(x)
    items = strata["gate only"] + strata["headline only"]
    for s, n in SAMPLE.items():
        items += random.Random(f"{SEED}:{s}").sample(strata[s], n)
    items.sort(key=lambda x: (x["paper"], x["pos"]))          # so the order below carries nothing of the strata
    random.Random(f"{SEED}:order").shuffle(items)
    return items


# --- the Lean an item needs -----------------------------------------------------------------------------------

def declarations(text, origin):
    """Top-level declarations of a file, each with its docstring: [{name, kind, src, origin}]."""
    out, cur, doc, in_doc = [], None, [], False
    for line in text.splitlines():
        if in_doc:
            doc.append(line)
            in_doc = "-/" not in line
            continue
        if line.startswith("/--"):
            cur, doc, in_doc = None, [line], "-/" not in line
            continue
        if line.startswith("/-"):
            cur, doc, in_doc = None, [], False
            continue
        m = START.match(line)
        if m:
            cur = {"kind": m[1], "name": m[2], "src": doc + [line], "origin": origin}
            out.append(cur)
            doc = []
        elif re.match(r"^(namespace|end|open|import|section|variable|set_option|deriving|#)\b", line) and not line.startswith("deriving"):
            cur = None
        elif cur is not None:
            cur["src"].append(line)
    for d in out:
        d["src"] = "\n".join(d["src"]).rstrip()
    return out


def statement(src):
    """A theorem without its proof."""
    depth, i, body = 0, 0, src
    start = src.find("-/") + 2 if src.startswith("/--") else 0
    i = start
    while i < len(body):
        c = body[i]
        if c == '"':
            i = body.index('"', i + 1) if '"' in body[i + 1:] else len(body)
        elif c in "([{⟨":
            depth += 1
        elif c in ")]}⟩":
            depth -= 1
        elif depth == 0 and body.startswith(":=", i) and not re.search(r"\b(let|have)\b[^\n;]*$", body[start:i]):
            return body[:i].rstrip()
        i += 1
    return body


def names(src):
    code = re.sub(r"/--.*?-/", " ", src, flags=re.S)
    code = re.sub(r'"(?:[^"\\]|\\.)*"', " ", code)
    code = re.sub(r"--[^\n]*", " ", code)
    out = set()
    for t in IDENT.findall(code):
        out.add(t)
        parts = t.strip(".").split(".")
        out |= {".".join(parts[:k]) for k in range(1, len(parts) + 1)}
        out |= {"." + p for p in parts[1:]}
    return out


def imports(text):
    return [m for m in re.findall(r"(?m)^import Organum\.(\w+)", text) if m != "Core"]


def lean_for(x):
    """(theorem statement or None, the words and records it reaches, in file order)."""
    key, run = x["result"]["key"], x.get("run", RUN)
    files, todo = {}, [key]
    while todo:
        k = todo.pop()
        if k not in files:
            files[k] = (run / "papers" / key / f"{key}.lean" if k == key else run / "accepted" / f"{k}.lean").read_text()
            todo += imports(files[k])
    decls = []
    for k in sorted(files, key=lambda k: k == key):
        decls += declarations(files[k], "paper" if k == key else "library")
    by, last = {}, {}
    for d in decls:
        by[d["name"]] = d
        if "." in d["name"]:
            last.setdefault("." + d["name"].split(".")[-1], []).append(d)
    e = x["entry"]
    if not e.get("theorem"):
        return None, []
    thm = by[e["theorem"]]
    st, seen, todo = statement(thm["src"]), {}, []
    todo = [st]
    while todo:
        for n in names(todo.pop()):
            for d in ([by[n]] if n in by else []) + last.get(n, []):
                if d["name"] and id(d) not in seen and d is not thm and d["kind"] not in ("theorem", "lemma") and not d["name"].endswith("_intake"):
                    seen[id(d)] = d
                    todo.append(d["src"])
    # a dotted last component can also be a structure field; keep a function reached that way only if its type is there
    kept = [d for d in decls if id(d) in seen]
    types = {d["name"] for d in kept if d["kind"] in ("structure", "inductive", "abbrev", "class")}
    kept = [d for d in kept if "." not in d["name"] or d["name"].rsplit(".", 1)[0] in types]
    return st, kept


def is_record(d):
    return bool(re.fullmatch(r"R[0-9a-f]{16}", d["name"]))


RECORD = re.compile(r"(?m)^(?:private )?def (R[0-9a-f]{16})(?![\w'])")


def quotes_by_record(x):
    """The reader's verbatim quotes for each record. The reader wrote placeholder names, which the build then replaced
    by hash names in place, so the k-th record of its last reply is the k-th record of the final file."""
    d, key = RUN / "papers" / x["result"]["key"], x["result"]["key"]
    code = max(re.findall(r"```lean\n(.*?)```", load(sorted(d.glob("reader[0-9].json"))[-1])["text"], re.S), key=len)
    before, after = RECORD.findall(code), RECORD.findall((d / f"{key}.lean").read_text())
    if len(before) != len(after) or len(set(before)) != len(before):
        raise SystemExit(f"{key}: records of the reply and of the file do not line up")
    plain = lambda s: norm(re.sub(r"\bR[0-9a-f]{16}\b", "R", s))
    if plain(code) != plain((d / f"{key}.lean").read_text()):
        raise SystemExit(f"{key}: the reply and the file differ in more than the records' names")
    to = dict(zip(before, after))
    out = {}
    for q in x["result"]["meta"].get("records", []):
        q_ = out.setdefault(to.get(q["name"], q["name"]), [])
        if norm(q["quote"]) not in q_:
            q_.append(norm(q["quote"]))
    return out


def other_quotes(meta):
    """For a claim with no theorem: every passage the reader quoted from the paper, without its remarks on them."""
    out = []
    for q in [q["quote"] for k in ("records", "not_recorded") for q in meta.get(k) or [] if q.get("quote")] + (meta.get("quoted") or []):
        if norm(q) not in out:
            out.append(norm(q))
    return out


def item(x, accounts):
    e, r = x["entry"], x["result"]
    st, decls = lean_for(x)
    key = f"{x['paper']}:{x['pos']}"
    used = {n.split(".")[-1] for n in (r["certificates"].get(e.get("theorem")) or {}).get("records", [])}
    shown = {d["name"] for d in decls if is_record(d)}
    quotes = x["quotes"] if "quotes" in x else quotes_by_record(x)
    own = x["result"]["key"]            # another paper's id would say that its file joined the library
    strip = lambda s: re.sub(r"\bW\d{6,}\b(?!_)", lambda m: m[0] if m[0] == own else "library", s)
    src = load(x.get("run", RUN) / "papers" / x["paper"] / "source.json")
    marks = [{"word": w.get("word"), "why": w.get("why")} for c in r["meta"].get("claims", []) if norm(c["claim"]) == norm(x["claim"])
             for w in c.get("not_stated_words") or []]
    return {"key": key, "claim": x["claim"], "title": x["test"]["title"], "date": x["test"]["date"],
            "abstract": x["test"]["abstract"], "pdf": re.sub(r"arxiv\.org/e-print/", "arxiv.org/abs/", src["url"]), "doi": x["test"]["doi"],
            "status": e["status"], "why_no_theorem": None if e.get("theorem") else e.get("why"), "marks": marks if st else [],
            "theorem": st, "words": [{"name": d["name"], "library": d["origin"] == "library", "src": strip(d["src"])} for d in decls if not is_record(d)],
            "records": [{"name": d["name"], "src": strip(d["src"]), "quotes": quotes.get(d["name"], []),
            } for d in decls if is_record(d)],
            "only_in_proof": sorted(used - shown), "not_in_certificate": sorted(shown - used),
            "other_quotes": [] if st else other_quotes(r["meta"]),
            "account": accounts.get(key)}


def examples():
    """The worked examples (examples.json), from development papers: the same fields as an item, with the answer and why."""
    papers = {p["id"]: p for p in load(BENCH / "dev6-claims.json")["papers"]}
    out = []
    for ex in load(HERE / "examples.json"):
        run = BENCH / "runs" / "dev6"
        r = load(run / "papers" / ex["paper"] / "result.json")
        e = r["claim_map"][ex["k"] - 1]
        x = {"paper": ex["paper"], "pos": ex["k"], "claim": e["claim"], "entry": e, "result": r, "test": papers[ex["paper"]], "run": run,
             "quotes": ex["quotes"]}         # a development run keeps no replies to match the quotes by
        i = item(x, {f"{ex['paper']}:{ex['k']}": ex["account"]})
        out.append({**i, "extra": ex.get("extra", []), "answer": ex["answer"], "reasons": ex["reasons"], "why": ex["why"]})
    return out


def write(path, rows):
    path.write_text("[\n" + ",\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n]\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dump")
    a = ap.parse_args()
    f = HERE / "accounts.json"
    accounts = load(f) if f.exists() else {}
    items = [{"n": n, **item(x, accounts)} for n, x in enumerate(draw(judged()), 1)]
    if a.dump:
        Path(a.dump).write_text(json.dumps(items, indent=1, ensure_ascii=False))
        return
    missing = [i["key"] for i in items if not i["account"]]
    if missing:
        raise SystemExit(f"no plain account for {len(missing)} items: {missing[:5]}")
    (HERE / "set").mkdir(exist_ok=True)
    write(HERE / "set" / "items.json", items)
    write(HERE / "set" / "examples.json", examples())
    print(f"{len(items)} items")


if __name__ == "__main__":
    main()
