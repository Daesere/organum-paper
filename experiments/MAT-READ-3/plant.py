"""Planted errors (seed 0) on S r1: 50 records with one value multiplied by 1.1, 30 claims with one comparison or constant
changed. Each is run through A0's grounding check (experiments/MAT-READ-1/grounding.py: the altered value or the claim's
numeric constants must appear in the paper text) and through S's stage 6 (digits of the value in its quoted sentence, then
Haiku back-translation judged against the sentence). `caught` = flagged by the check."""
import json, random, re, sys
from decimal import Decimal
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import llm, staged, staged_new  # noqa: E402
import grounding  # noqa: E402

H = Path.home() / "organum-data"
D = H / "mat-read-3"
TEXTS = H / "mat-read-1" / "papers"
FLIP = {"<": ">", ">": "<", "≤": "≥", "≥": "≤"}


def alter_claim(stmt: str, rng: random.Random):
    """Change one comparison, else one numeric constant (the digits of a literal is moved by one in its last place)."""
    ops = [m for m in re.finditer(r"(?<![-=:<>])(<|>|≤|≥)(?![=>])", stmt)]
    if ops:
        m = rng.choice(ops)
        return stmt[:m.start()] + FLIP[m.group(1)] + stmt[m.end():], "comparison"
    lits = [m for m in re.finditer(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])", stmt)]
    if lits:
        m = rng.choice(lits)
        new = str(Decimal(m.group(0)) + Decimal(1).scaleb(-len(m.group(0).split(".")[1]) if "." in m.group(0) else 0))
        return stmt[:m.start()] + new + stmt[m.end():], "constant"
    return None, None


def main():
    import anthropic
    rng = random.Random(0)
    client = anthropic.Anthropic()
    m = llm.LLM(client)
    runs = {f.stem: json.loads(f.read_text()) for f in sorted((D / "Snew_r1").glob("*.json"))}
    readers = {k: staged_new.ReaderNew(k, (TEXTS / f"{k}.txt").read_text(), m, None, tag="plant", lns="plant") for k in runs}
    # ---- records
    pool = []
    for k, r in runs.items():
        ok_items = {i["id"] for i in r["items"] if i["status"] == "record"}
        for rec in r["records"]:
            if rec["item"] in ok_items and abs(rec["v"]) >= 10 and not staged_flag(rec) and round(rec["v"] * 1.1) != rec["v"] \
                    and staged.value_sig(round(rec["v"] * 1.1)) != staged.value_sig(rec["v"]):
                pool.append((k, rec))
    pick = rng.sample(pool, min(50, len(pool)))
    planted = []
    for k, rec in pick:
        new = round(rec["v"] * 1.1)
        dec = len(rec["number"].split(".")[1]) if "." in rec["number"] else 0
        p = dict(rec); p["v_orig"], p["v"] = rec["v"], new
        p["number"] = str(Decimal(new).scaleb(-dec))
        p["fields"] = rec["fields"].replace(f"value {rec['number']} ", f"value {p['number']} ")
        planted.append((k, p))
    out_r = []
    for k, p in planted:
        text = (TEXTS / f"{k}.txt").read_text()
        g = grounding.check_record(text, [{"id": 1, "locator": ""}], {"name": p["name"], "v": p["v"], "feat": "", "doc": "", "source": 1})
        p["a0_caught"] = not g["value"]
        p["digits_ok"] = staged.value_sig(p["v"]) in staged.digits_in(readers[k].units[p["unit"]]["text"])
    for k in runs:
        objs = [p for kk, p in planted if kk == k]
        if objs:
            readers[k].judge(objs, lambda r: r["fields"], lambda r: readers[k].quote_of(r["unit"], r["quote"]))
    for k, p in planted:
        p["s6_caught"] = bool(not p["digits_ok"] or p["verdict"] == "different" or p.get("vacuous"))
        out_r.append({"paper": k, "name": p["name"], "v_orig": p["v_orig"], "v": p["v"], "a0_caught": p["a0_caught"], "s6_digits": not p["digits_ok"],
                      "s6_judge": p["verdict"] == "different", "s6_caught": p["s6_caught"], "quote": p["quote"][:200], "says": p["says"]})
    # ---- claims
    cpool = [(k, c) for k, r in runs.items() for c in r["claims"] if c.get("outcome") and c.get("stmt")]
    cpick = rng.sample(cpool, min(30, len(cpool)))
    out_c = []
    for k, c in cpick:
        new, kind = alter_claim(c["stmt"], rng)
        if new is None:
            continue
        text = (TEXTS / f"{k}.txt").read_text()
        lits = re.findall(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])", new)
        sigs = grounding.number_sigs(text)
        a0 = any(staged.value_sig(int(re.sub(r"\D", "", x) or 0)) not in sigs for x in lits)
        out_c.append({"paper": k, "item": c["item"], "kind": kind, "orig": c["stmt"], "new": new, "a0_caught": a0, "quote": c["quote"], "unit": c["unit"],
                      "fields": "Lean statement: " + new})
    for k in runs:
        objs = [c for c in out_c if c["paper"] == k]
        if objs:
            readers[k].judge(objs, lambda c: c["fields"], lambda c: readers[k].quote_of(c["unit"], c["quote"]))
    for c in out_c:
        c["s6_caught"] = bool(c["verdict"] == "different" or c.get("vacuous") or not re.search(r"\br\d+_", c["new"]))
    res = {"seed": 0, "records": out_r, "claims": out_c, "records_pool": len(pool), "claims_pool": len(cpool),
           "records_planted": len(out_r), "claims_planted": len(out_c),
           "records_caught": {"A0 grounding": sum(x["a0_caught"] for x in out_r), "S-new stage 6": sum(x["s6_caught"] for x in out_r)},
           "claims_caught": {"A0 grounding": sum(x["a0_caught"] for x in out_c), "S-new stage 6": sum(x["s6_caught"] for x in out_c)},
           "tokens": m.snapshot(), "cost_usd": m.cost()}
    (D / "planted.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    print({k: v for k, v in res.items() if k not in ("records", "claims", "tokens")})


def staged_flag(rec):
    return rec.get("digits_ok") is False or rec.get("verdict") == "different" or rec.get("vacuous")


if __name__ == "__main__":
    main()
