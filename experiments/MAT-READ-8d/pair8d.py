"""MAT-READ-8d step 3, code only: pair the claims of side A (A2 restated) and side X (second reader) by the source quotes they rest on.
A claim's quotes = the quotes of the records named in its `claimX_holds` statement (and in its def, for records it names there).
Pair if two claims share a quote (same sentence: equal after whitespace/case normalisation, or one contains the other) or their quote token
sets overlap by >= 50% of the smaller set (alphanumeric tokens, lower-cased). One-to-one, best overlap first. Logs unpaired claims on both sides.
  python3 pair8d.py"""
import json, re
from pathlib import Path
D = Path.home() / "organum-data"
THRESH = 0.5

def recs(jpath):
    t = Path(jpath).read_text()
    try: obs = json.loads(t)["observations"]
    except Exception:
        obs = []
    out = {}
    for o in obs: out[o["record"].split(".")[-1]] = o["quote"]
    return out

def norm(s): return " ".join(re.findall(r"[a-z0-9]+", s.lower()))
def toks(s): return set(re.findall(r"[a-z0-9]+", s.lower()))

def claims(lean, rec):
    res = {}
    names = re.findall(r"(?m)^def (claim\w+)", lean)
    for n in names:
        m = re.search(r"(?ms)^theorem " + n + r"_holds\b(.*?):=", lean)
        d = re.search(r"(?ms)^def " + n + r"\b(.*?)^(?:theorem|def|/--|abbrev|end |namespace )", lean + "\ntheorem x")
        text = (m.group(1) if m else "") + " " + (d.group(1) if d else "")
        ids = set(re.findall(r"[A-Za-z_][\w']*", text))
        used = sorted(i for i in ids if i in rec)
        if m: res[n] = {"records": used, "quotes": sorted({rec[i] for i in used})}
    return res

def score(qa, qb):
    na, nb = [norm(q) for q in qa], [norm(q) for q in qb]
    same = any(a == b or a in b or b in a for a in na for b in nb if a and b)
    ta, tb = set().union(*[toks(q) for q in qa]) if qa else set(), set().union(*[toks(q) for q in qb]) if qb else set()
    ov = len(ta & tb) / min(len(ta), len(tb)) if ta and tb else 0.0
    return same, ov

def main():
    allres = {}
    for key in ("P1", "P2"):
        A = claims((D / "mat-read-8d/A" / f"{key}.lean").read_text(), recs(D / "mat-read-8b/A2" / f"{key}.json"))
        X = claims((D / "mat-read-8d/X" / f"{key}.lean").read_text(), recs(D / "mat-read-8d/X" / f"{key}.json"))
        cands = []
        for a, ra in A.items():
            for x, rx in X.items():
                same, ov = score(ra["quotes"], rx["quotes"])
                if same or ov >= THRESH: cands.append((same, ov, a, x))
        cands.sort(key=lambda c: (c[0], c[1]), reverse=True)
        ua, ux, pairs = set(), set(), []
        for same, ov, a, x in cands:
            if a in ua or x in ux: continue
            ua.add(a); ux.add(x); pairs.append({"a": a, "x": x, "same_quote": same, "overlap": round(ov, 2)})
        allres[key] = {"A_claims": len(A), "X_claims": len(X), "pairs": pairs,
                       "unpaired_a": [{"claim": a, "records": A[a]["records"]} for a in A if a not in ua],
                       "unpaired_x": [{"claim": x, "records": X[x]["records"]} for x in X if x not in ux],
                       "no_quotes_found": [n for n, v in {**A, **X}.items() if not v["quotes"]]}
        print(key, "claims A", len(A), "X", len(X), "pairs", len(pairs), "unpaired A", len(A) - len(ua), "X", len(X) - len(ux))
        for p in pairs: print("  ", p)
        print("  no quotes found for:", allres[key]["no_quotes_found"])
        print("  unpaired X:", [u["claim"] for u in allres[key]["unpaired_x"]])
    (D / "mat-read-8d/pairs.json").write_text(json.dumps(allres, indent=1))
main()
