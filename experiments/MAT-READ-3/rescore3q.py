"""MAT-READ-3q step 2 (code only): 3p's saved reads of 2104.10991 with the unit check that reads a cell's row label, column header,
then caption; the ledger redone. Verdicts, digits and records are the saved ones. Writes rescored reads to
~/organum-data/mat-read-3/3q/rescored/read_<run>/<paper>.json."""
import json
from pathlib import Path
from types import SimpleNamespace

from step4_3p import latex_of  # also puts the harness on sys.path
from organum_harness import staged_3c, staged_3d

H = Path.home() / "organum-data" / "mat-read-3"
PAPER, RUNS = "2104.10991", ("r1", "r2")


def known():
    cs = [c for f in ("3c/units.json", "3c/units_new.json", "3p/units.json") if (H / f).exists() for c in json.loads((H / f).read_text())["concepts"]]
    return staged_3c.known_units([{"concepts": cs}])


def cells_of(parsed):
    caps = {t["id"]: t["caption"] for t in parsed["tables"]}
    return {c["id"]: (c, caps[u["table"]]) for u in parsed["units"] if u["kind"] == "row" for c in u["cells"] if "row" in c}


def rescore(res, cells, units):
    """The read with its unit check and ledger redone. Sentence records keep their saved check."""
    changed = 0
    for r in res["records"]:
        if r["cand"] in cells:
            new = staged_3c.unit_error(r, "", "", units, cell=cells[r["cand"]])
            changed += new != r["unit_check"]
            r["unit_check"], r["unit_ok"] = new, new != "wrong"
    rec_items = {r["item"] for r in res["records"]}
    claim_items = {c["item"] for c in res["claims"] if c.get("outcome")}
    for it in res["items"]:
        if it["id"] in rec_items or it["id"] in claim_items or (it.get("condition_of") and it["status"] in
                ("condition of record", "condition of lost record", "failed check")):
            it["status"] = None
            it["notes"] = [n for n in it.get("notes") or [] if not n.startswith(("flagged by", "claim flagged", "condition of"))]
    log = {}
    fake = SimpleNamespace(items=res["items"], records=res["records"], claims=res["claims"], log=log, key=res["paper"], run=res["run"],
                           by_id=lambda: {it["id"]: it for it in res["items"]})
    fake.flagged = lambda o: bool(o.get("digits_ok") is False or o.get("verdict") == "different" or o.get("vacuous")
                                  or o.get("vacuous_code") or o.get("unit_ok") is False)     # as Reader3d.flagged
    staged_3d.Reader3d.ledger(fake)
    res["log"]["ledger"] = log["ledger"]
    return changed


def main():
    cells, units = cells_of(latex_of(PAPER)), known()
    for run_ in RUNS:
        res = json.loads((H / "3p" / f"read_{run_}" / f"{PAPER}.json").read_text())
        same = json.loads(json.dumps(res))              # self-check: with no cell changed the redone ledger is the saved one
        rescore(same, {}, units)
        assert [i["status"] for i in same["items"]] == [i["status"] for i in res["items"]], "the redone ledger differs from the saved one"
        before = sum(it["kind"] == "data" and it["status"] in ("record", "condition of record") for it in res["items"])
        changed = rescore(res, cells, units)
        out = H / "3q" / "rescored" / f"read_{run_}"
        out.mkdir(parents=True, exist_ok=True)
        (out / f"{PAPER}.json").write_text(json.dumps(res, ensure_ascii=False, indent=1) + "\n")
        st = res["log"]["ledger"]["numbers_by_status"]
        print(run_, "kept", before, "->", st.get("record", 0) + st.get("condition of record", 0), "| unit checks changed", changed,
              "| failed check", st.get("failed check"), "| judged different", sum(r.get("verdict") == "different" for r in res["records"]))


if __name__ == "__main__":
    main()
