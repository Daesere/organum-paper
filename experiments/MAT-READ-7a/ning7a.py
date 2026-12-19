"""MAT-READ-7a step 7, Ning (dev only): left's band-gap records in Ning et al.'s shape (material with qualifiers, value in eV, value
class), their exclusions, one-to-one matching per paper against their arXiv annotation, precision, recall, null precision; then
every unmatched record judged against the paper, and the corrected scores.

  python3 -u ning7a.py words     code only: the distinct properties of records that could be a gap (picked by hand, before any gold
                                 is read, into bandgap_words.json)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u ning7a.py score

Value in eV: the record's unit, as Organum defines it (mantissa and power of ten in joules), over the electronvolt's.
Only the dev papers' rows of the annotation are kept; no other paper's row is printed, written or sent anywhere."""
import collections
import json
import os
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal
from pathlib import Path

import run7a
import measure7a as M
from organum_harness import llm

HERE = Path(__file__).resolve().parent
DATA = run7a.DATA
PAPERS = M.PAPERS
DEV = sorted(k for k, p in PAPERS.items() if p["kind"] == "dev")
EV = Decimal("1602176634e-28")
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))
from ning_draw import key as ning_key, sheet_rows  # noqa: E402

CLASSES = {"1": "Fixed", "2": "Estimated", "3": "Range", "4": "Bounded", "5": "Change"}


# ---- ours
ENERGY = ("length := Int.ofNat 2, mass := Int.ofNat 1, time := Int.negSucc 1, current := Int.ofNat 0, "
          "temperature := Int.ofNat 0, amount := Int.ofNat 0")


def is_energy(o: dict) -> bool:
    return o["amount"][0] != "words" and ENERGY in " ".join(o["r"]["si"].split())


def candidate(o: dict) -> bool:
    return is_energy(o) or bool(re.search(r"(?i)gap|gapless|metal|insulat|semiconduct", o["r"]["property"] + o["r"]["P"]))


def prop_key(o: dict) -> str:
    return " ".join(f"{o['r']['P']} = {o['r']['property']}".split())


def words():
    seen = collections.defaultdict(list)
    for k in DEV:
        for o in M.load("L", k):
            if candidate(o):
                seen[prop_key(o)].append((k, o["quote"][:110], o["r"]["unit"]))
    for n, (p, v) in enumerate(sorted(seen.items())):
        print(f"{n:3} [{len(v)}] {p}\n      {v[0][0]} {v[0][2]} :: {v[0][1]}" + (f"\n      {v[-1][0]} {v[-1][2]} :: {v[-1][1]}" if len(v) > 1 else ""))
    (DATA / "props.json").write_text(json.dumps(sorted(seen), indent=1, ensure_ascii=False))


def value_class(o: dict, values: list) -> str:
    shape, full, quote = o["r"]["shape"], o["r"]["full"], o["quote"]
    if shape == "comparison":
        return "Change"
    if shape == "bound":
        return "Bounded"
    if shape == "interval" or (shape in ("point", "parameter") and len(values) > 1) or "±" in quote and len(values) > 1:
        return "Range"
    if re.search(r"[~≈≃]|\\sim|\\approx|\\simeq|\b(about|approximately|around|roughly|nearly|ca\.)\b", quote):
        return "Estimated"
    return "Fixed"


def material(o: dict) -> str:
    r = o["r"]
    base = " ".join(x for x in (r.get("formula", ""), r.get("phase", ""), r.get("label", "")) if x)
    extra = [r["conditions"]] if M.word_of(r["C"]) else []
    return base + "".join(f" [conditions: {' '.join(x.split())[:200]}]" for x in extra)


def project(k: str, gap_props: set) -> tuple[list, dict]:
    """(records in Ning's shape, deduplicated, what was left out and why)."""
    out, left_out, seen = [], collections.Counter(), set()
    for o in M.load("L", k):
        if prop_key(o) not in gap_props:
            continue
        if o["amount"][0] == "words":
            if re.search(r"(?i)gapless|zero[ -]?(band[ -]?)?gap|metallic|no (band[ -]?)?gap", o["r"]["full"] + o["quote"]):
                values = [Decimal(0)]
            else:
                left_out["no number"] += 1
                continue
        elif not is_energy(o):
            left_out["not an energy (wavelength, wavenumber, ...)"] += 1
            continue
        else:
            values = [x / EV for x in o["amount"][1]]
        cls = value_class(o, values)
        rec = {"paper": k, "material": material(o), "values": [float(round(x, 6)) for x in values], "class": cls,
               "quote": o["quote"], "shape": o["r"]["shape"], "name": o["r"]["name"]}
        same = (re.sub(r"[^a-z0-9]", "", rec["material"].lower()), tuple(rec["values"]), cls)
        if same in seen:
            left_out["duplicate"] += 1
            continue
        seen.add(same)
        out.append(rec)
    return out, left_out


# ---- theirs
def gold() -> dict:
    rows_ = [ln.split("\t") for ln in (HERE.parent / "MAT-READ-4" / "ning_dev.tsv").read_text().split("\n")[1:] if ln]
    want = {}
    for index, doi, arxiv in rows_:
        for x in (doi, arxiv, f"{index}_{doi}"):
            want[ning_key(x)] = arxiv
    every = [ln.split("\t") for ln in (HERE.parent / "MAT-READ-4" / "ning_list.tsv").read_text().split("\n")[1:] if ln]
    known = {ning_key(x) for index, doi, arxiv in every for x in (doi, arxiv, f"{index}_{doi}")}
    rows = sheet_rows(Path(DATA) / "ning-repo" / "HOME_arxiv" / "manual_arxiv.xlsx")
    head = next(rows)
    col = {t: c for c, t in head.items() if t}
    extra = chr(ord(col["Value Class"]) + 1)
    out, current = {k: [] for k in DEV}, None
    for r in rows:
        ids = [ning_key(r[c]) for c in (col["index"], col["doi"]) if r.get(c)]
        found = [want[i] for i in ids if i in want]
        if found:
            current = found[0]
        elif r.get(col["doi"]) or any(i in known for i in ids):
            current = None                                       # another paper's rows start: nothing of them is kept
        if current and re.search(r"\d", r.get(col["Manual"], "")):
            raw = r[col["Manual"]]
            nums = [float(x) for x in re.findall(r"(?<![\w.])\d+(?:\.\d+)?", raw.replace("−", "-"))]
            if "mev" in raw.lower():
                nums = [x / 1000 for x in nums]
            classes = [CLASSES.get(str(r.get(c, "")).split(".")[0], str(r.get(c, ""))) for c in (col["Value Class"], extra) if r.get(c)]
            out[current].append({"id": f"G{len(out[current])}", "material": r.get(col["material"], ""), "raw": raw, "values": nums,
                                 "classes": classes, "source": r.get(col["source"], "")})
    return out


def same_values(a: list, b: list) -> bool:
    near = lambda x, y: abs(x - y) <= 1e-6 + 1e-9 * abs(y)
    return len(a) == len(b) and all(near(x, y) for x, y in zip(sorted(a), sorted(b)))


MATERIAL = """Two records give a band gap with the same numbers from one paper. Each names the material. Say whether record B names the same material as record A, including the categorical information needed to tell this gap apart from the paper's other gaps (phase, magnetic order, direct or indirect, method or functional where A states one).
- "same": yes.
- "insufficient": the same material, but B lacks information A needs to identify which gap this is.
- "different": another material or another gap.
Reply with one JSON object and nothing else: {"verdict": "same" | "insufficient" | "different", "why": "one line"}"""

CHECK = """You check one band-gap record extracted from the paper above. It is correct when: the paper states (in its text or tables, not only in a figure) a band gap with this value for this material; the material description, with its qualifiers, identifies which gap it is; the value in eV is the paper's; and the value class is right (Fixed: a single value; Estimated: the paper says about or ~; Range: a range or an uncertainty; Bounded: more or less than; Change: an increase or decrease). A gap given only as a wavelength does not count. An energy that is not a band gap (a binding energy, an error statistic, a level position) does not count.
Reply with one JSON object and nothing else: {"correct": true | false, "why": "one line"}"""

SAME = """A band-gap record judged correct did not match the annotation by the strict rules. Say which annotated record, if any, states the same band gap of the same material (the wording of the material, the value class or rounding may differ). Reply with one JSON object and nothing else: {"same_as": "<id>" | null, "why": "one line"}"""


def ask(system: str, user: str, want: str) -> dict:
    p = M.J.call(system, user)["parsed"]
    assert want in p, p
    return p


def maximum_matching(n: int, edges: dict) -> dict:
    owner = {}

    def place(i, seen):
        for j in edges.get(i, []):
            if j not in seen:
                seen.add(j)
                if j not in owner or place(owner[j], seen):
                    owner[j] = i
                    return True
        return False

    for i in range(n):
        place(i, set())
    return owner


def score():
    llm.SUB_LOG["path"] = str(DATA / "sub_command.log")
    M.J.REPLIES.mkdir(exist_ok=True)
    gap_props = set(json.loads((HERE / "bandgap_words.json").read_text()))
    ours = {k: project(k, gap_props) for k in DEV}
    theirs = gold()
    res = {"papers": {}}
    tot = collections.Counter()
    for k in DEV:
        recs, left_out = ours[k]
        g = theirs[k]
        cands = [(i, j) for i, o in enumerate(recs) for j, x in enumerate(g) if same_values(o["values"], x["values"])]
        with ThreadPoolExecutor(8) as ex:
            verdicts = list(ex.map(lambda c: ask(
                MATERIAL, f"Record A material: {g[c[1]]['material']}\nRecord A's sentence: {g[c[1]]['source']}\n\n"
                          f"Record B material: {recs[c[0]]['material']}\nRecord B's sentence: {recs[c[0]]['quote']}\n"
                          f"Values (eV): {recs[c[0]]['values']}", "verdict")["verdict"], cands))
        strict, loose = {}, {}
        for (i, j), v in zip(cands, verdicts):
            if v == "same":
                loose.setdefault(i, []).append(j)
                if recs[i]["class"] in g[j]["classes"]:
                    strict.setdefault(i, []).append(j)
        strict, loose = maximum_matching(len(recs), strict), maximum_matching(len(recs), loose)
        unmatched = [i for i in range(len(recs)) if i not in strict.values()]
        paper = f"## The paper\n\n<paper>\n{PAPERS[k]['text']}\n</paper>\n\n"
        show = lambda o: f"material: {o['material']}\nvalue (eV): {o['values']}\nvalue class: {o['class']}\nquoted: {o['quote']}"
        with ThreadPoolExecutor(8) as ex:
            checks = list(ex.map(lambda i: ask(paper + CHECK, show(recs[i]), "correct"), unmatched))
        free = [j for j in range(len(g)) if j not in strict]
        extra, used, dup = [], set(), 0
        for i, c in zip(unmatched, checks):
            if c["correct"] is not True:
                continue
            listing = "\n".join(f"{x['id']} | {x['material']} | {x['raw']} eV | {x['source'][:300]}" for x in g) or "(none)"
            same = ask(SAME, f"The record:\n{show(recs[i])}\n\nThe annotation:\n{listing}", "same_as")["same_as"]
            j = next((j for j, x in enumerate(g) if x["id"] == same), None)
            if j is None:
                extra.append(i)
            elif j in strict or j in used:
                dup += 1
            else:
                used.add(j)
        tp = len(strict)
        row = {"gold": len(g), "ours": len(recs), "left out": left_out, "tp": tp, "tp without class": len(loose),
               "unmatched judged": len(unmatched), "unmatched correct": sum(c["correct"] is True for c in checks),
               "correct and annotated": len(used), "correct and not annotated": len(extra), "correct duplicates": dup,
               "records": [{**o, "matched": next((g[j]["id"] for j, i2 in strict.items() if i2 == i), None),
                            "judge": next((c for i2, c in zip(unmatched, checks) if i2 == i), None)} for i, o in enumerate(recs)],
               "annotation": g}
        res["papers"][k] = row
        for x in ("gold", "ours", "tp", "tp without class", "correct and annotated", "correct and not annotated", "correct duplicates",
                  "unmatched judged", "unmatched correct"):
            tot[x] += row[x]
        tot["null papers"] += not g
        tot["null kept empty"] += not g and not recs
        tot["null kept empty, corrected"] += not g and not any(c["correct"] is True for c in checks) and not recs
    ratio = lambda a, b: round(a / b, 3) if b else None
    tp2 = tot["tp"] + tot["correct and annotated"] + tot["correct and not annotated"]
    res["totals"] = dict(tot)
    res["as published"] = {"precision": ratio(tot["tp"], tot["ours"]), "recall": ratio(tot["tp"], tot["gold"]),
                           "null precision": ratio(tot["null kept empty"], tot["null papers"])}
    res["without value class"] = {"precision": ratio(tot["tp without class"], tot["ours"]), "recall": ratio(tot["tp without class"], tot["gold"])}
    res["corrected"] = {"precision": ratio(tp2, tot["ours"] - tot["correct duplicates"]),
                        "recall": ratio(tp2, tot["gold"] + tot["correct and not annotated"])}
    (DATA / "ning.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print(json.dumps({a: b for a, b in res.items() if a != "papers"}, indent=1))
    for k, v in res["papers"].items():
        print(k, {a: b for a, b in v.items() if a not in ("records", "annotation")})


if __name__ == "__main__":
    if sys.argv[1:] == ["words"]:
        words()
    elif sys.argv[1:] == ["score"]:
        if os.environ.get("ORG_ROUTE") != "sub":
            sys.exit("the judge runs on the subscription route only (ORG_ROUTE=sub)")
        score()
    else:
        sys.exit(__doc__)
