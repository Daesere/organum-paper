"""Reader3d (MAT-READ-3d) end to end with a stubbed model and compiler: no model call, no Lean."""
import json
import re
from pathlib import Path

from organum_harness import staged_3d, staged_3c, staged_new, paperparse, candidates, llm, libindex, staged, duplicates, vote

TEXT = """Phonons in AMM'Q3 compounds

2. Computational Methods
We used VASP with the PBE functional and a cutoff of 520 eV. Phonons were computed with Phono3py.

3. Results
The calculated lattice thermal conductivity of CsCdYTe3 is 0.82 W/mK at 300 K, see Ref. [12].
The band gap of MoS2 is 1.80 eV while that of MoSe2 is 1.54 eV.
MoS2 has a larger gap than MoSe2.

Table 1. Band gaps (eV) of monolayers.
Material | PBE | HSE
MoS2 | 1.67 | 2.16155,
WS2 | 1.81 | 2.03
"""

WMK = "W3n.WattPerMeterKelvin"
KNOWN = {**staged_3c.known_units([]), WMK: {"symbols": ["W/mK"], "dim": {"mass": 1, "length": 1, "time": -3, "temperature": -1}, "mant": 1, "exp": 0, "lib": False}}


class FakeWork:
    def __init__(self, d):
        self.work = Path(d); (self.work / "Reading").mkdir(parents=True, exist_ok=True); self.own = []; self.checks = 0
        self.entries = []
    def modules(self): return ["Lib", "W3n"]
    def text(self, m):
        if m == "Lib":
            return ("namespace Lib\n\n/-- a material -/\ninductive Mat where\n  | MoS2\n  | WS2\n  deriving DecidableEq, Repr\n\n"
                    "/-- conditions -/\nstructure Cond where\n  phase : Mat\n  deriving DecidableEq, Repr\n\nend Lib\n")
        return ("namespace W3n\n\n/-- a band gap -/\nstructure BandGapX where\n  src : BandGapX.Source\n  deriving DecidableEq, Repr\n\nend W3n\n\n"
                "namespace W3n.BandGapX\n\n/-- where the gap comes from -/\ninductive Source where\n  | pbe\n  | hse\n  deriving DecidableEq, Repr\n\nend W3n.BandGapX\n")
    def index_lines(self, members=False): return "Reading.Lib | Lib.Mat | structure [fills subject] | Type | a material\nReading.Lib | Lib.Calc | structure [fills method] | Type | a calc"
    def words(self): return {"Lib.Mat": {"doc": "a material", "module": "Lib"}, "Lib.Calc": {"doc": "a calculation method", "module": "Lib"}, "Lib.Cond": {"doc": "conditions", "module": "Lib"}}
    def definitions(self, used, cap=30000): return "-- defs of " + ", ".join(used)
    def slot_map(self): return {"Lib.Mat": "subject"}
    def imports_for(self, text): return "import Reading.Lib\n"
    def check(self, text):
        self.checks += 1
        if "BADEXPR" in text: return False, "Check.lean:9:4: error: unknown identifier 'BADEXPR'\n"
        return True, ""
    def build(self, mod, text):
        self.own.append(mod); return True, ""

class FakeLLM(llm.LLM):
    def __init__(self):
        super().__init__(None); self.fixed = set(); self.prompts = []
    def call(self, stage, model, content, *, msgs=None, max_tokens=None):
        p = (msgs or [{"content": content}])[-1]["content"] if msgs else content
        p0 = (msgs or [{"content": content}])[0]["content"] if msgs else content
        self._add(stage, model, {"input_tokens": 1000, "output_tokens": 100})
        self.prompts.append((stage, p0))
        if stage == "s2":
            ids = re.findall(r"^  (\S+\.v\d+): \"([^\"]*)\"", p0, re.M)
            out = []
            for iid, txt in ids:
                if txt == "300":
                    prev = iid.rsplit(".v", 1)[0] + ".v1"
                    out.append({"item": iid, "role": "condition", "of": prev, "what": "temperature"})
                elif txt == "12":
                    out.append({"item": iid, "role": "not a value", "why": "reference number"})
                elif txt == "520":
                    out.append({"item": iid, "role": "observation", "what": "cutoff", "words": {"subject": "none", "property": "new:CutoffEnergy", "conditions": "PUnit", "method": "Lib.Calc"}, "unit": "Organum.Materials.U.eV",
                                "new": [{"name": "CutoffEnergy", "slot": "property", "description": "plane-wave cutoff", "depends_on": []}]})
                else:
                    out.append({"item": iid, "role": "observation", "what": f"value {txt}", "words": {"subject": "Lib.Mat", "property": "new:BandGapX", "conditions": "Lib.Cond", "method": "Lib.Calc"},
                                "unit": "Organum.Materials.U.eV" if txt != "0.82" else "new:WattPerMeterKelvin", "symbol": "W/mK",
                                "new": [{"name": "BandGapX", "slot": "property", "description": "a band gap", "depends_on": []}]})
            return "```json\n" + json.dumps(out) + "\n```"
        if stage in ("s4", "s4fix"):
            if "did not compile" in p0:
                ids = re.findall(r"^  (\S+\.v\d+): ", p0, re.M)
                return "```json\n" + json.dumps([{"item": i, "status": "ok", "types": {"S": "Lib.Mat", "P": "W3n.BandGapX", "C": "Lib.Cond", "M": "Lib.Calc"},
                    "subject": "⟨⟩", "property": "⟨⟩", "conditions": "⟨⟩", "method": "⟨⟩", "unit": {"word": "Organum.Materials.U.eV"}, "obs_kind": "simulation"} if not i.startswith("T1r2c3") else
                    {"item": i, "status": "no compile", "why": "cannot"} for i in ids]) + "\n```"
            ids = re.findall(r"^  (\S+\.v\d+): ", p0, re.M)
            out = []
            for i in ids:
                cond = "{ temperatureK := 300 }" if "qualified by" in p0.split(i + ":", 1)[1].split("\n  ", 1)[0] + p0.split(i + ":", 1)[1][:400] and "S" in i else "⟨⟩"
                expr = "BADEXPR" if i.startswith("T1r") else "⟨⟩"
                unit = WMK if i == "S4.v1" else "Organum.Materials.U.eV"
                if i == "S6.v2":
                    unit = WMK                          # a wrong unit: the text writes eV
                out.append({"item": i, "status": "ok", "types": {"S": "Lib.Mat", "P": "W3n.BandGapX", "C": "Lib.Cond", "M": "Lib.Calc"},
                            "subject": expr, "property": "⟨⟩", "conditions": cond, "method": "⟨⟩", "unit": {"word": unit}, "obs_kind": "simulation"})
            return "```json\n" + json.dumps(out) + "\n```"
        if stage == "s5":
            return "```lean\nimport Organum\ndef stmt : Prop := True\ntheorem proof : stmt := trivial\n-- OUTCOME: proved\n```"
        if stage == "s6":
            ids = re.findall(r"^(X\d+):", p0, re.M)
            if "restatement" in p0:
                return "```json\n" + json.dumps([{"id": i, "verdict": "same", "vacuous": False, "why": ""} for i in ids]) + "\n```"
            return "```json\n" + json.dumps([{"id": i, "says": "a record"} for i in ids]) + "\n```"
        raise RuntimeError(stage)



def test_reader3d_numbers_end_once(tmp_path, monkeypatch):
    monkeypatch.delenv("ORG3D_DEFS", raising=False)
    _round(tmp_path, new=True)


def test_reader3d_old_defs_arm(tmp_path, monkeypatch):
    monkeypatch.setenv("ORG3D_DEFS", "old")
    _round(tmp_path, new=False)


def _round(tmp_path, new):
    p = paperparse.parse(TEXT)
    q, _ = paperparse.recover(TEXT, p)
    labels = {}
    for c in candidates.candidates_broad(q):
        u = next(x for x in q["units"] if x["id"] == c["unit"])
        lab = "claim" if "larger gap" in u["text"] else "data"
        labels[c["id"]] = {"label": lab, "votes": [lab] * 3}
    fl = FakeLLM()
    r = staged_3d.Reader3d("2104.10991", TEXT, fl, FakeWork(tmp_path), tag="S3dr1", run="r1", known=dict(KNOWN), labels=labels)
    assert r.methods.startswith("We used VASP")
    r.stage2(); r.propose()
    r.apply_units({pid: WMK for pid in r.unit_proposals})
    r.apply_words({pid: ("W3n.BandGapX" if pid.endswith("BandGapX") else None) for pid in r.word_proposals})
    r.stage4(); r.stage5(); r.stage6()
    led = r.ledger()
    st = {it["id"]: it["status"] for it in r.items}
    assert led["closes"]
    assert st["S4.v1"] == "record" and st["S4.v2"] == "condition of record"      # 300 K written into the record's conditions
    assert st["S5.v1"] == "out of scope"                                          # a reference number
    assert st["S2.v1"] == "word not definable"                                    # its words did not compile; ends alone
    assert st["S6.v1"] == "record"                                                # two numbers of one sentence, each its own item
    assert st["S6.v2"] == "failed check" and "unit" in " ".join(next(i for i in r.items if i["id"] == "S6.v2")["notes"])
    assert st["T1r3c3.v1"] == "record"                                            # failed once, repaired; others not removed
    assert st["T1r2c3.v1"] == "no compile after repair"
    main = [p for s_, p in fl.prompts if s_ == "s4" and "did not compile" not in p.split("\n", 1)[0]]
    fix = [p for s_, p in fl.prompts if s_ == "s4fix" and "did not compile" in p.split("\n", 1)[0]]
    assert main and fix
    if new:                                                   # full-name headers in the main prompt, definitions in the repair prompt
        assert all("write it in full as" in p for p in main) and all("<definitions>" in p for p in fix)
    else:                                                     # as in a98e720: the named words only, none in the repair prompt
        assert all("-- defs of" in p and "write it in full as" not in p for p in main) and all("<definitions>" not in p for p in fix)


def test_defs_text_full_names_and_helpers(tmp_path):
    r = staged_3d.Reader3d("2104.10991", TEXT, FakeLLM(), FakeWork(tmp_path), tag="S3dr1", run="r1", known=dict(KNOWN), labels={})
    t = r.defs_text(["W3n.BandGapX", "Lib.Cond"])
    assert "-- W3n.BandGapX: write it in full as `W3n.BandGapX`" in t
    assert "-- W3n.BandGapX.Source:" in t and "| hse" in t            # the helper type a field mentions
    assert "-- Lib.Mat:" in t                                          # the field type of Lib.Cond


def test_unglue_citation_in_table():
    text = ("Results\n\nTable 1. Gaps (eV).\nMaterial | PBE | HSE\nMoS2 | 1.67 | 2.16\nWS2 | 1.81 | 1.55158\nMoSe2 | 1.44 | 1.80\n\n"
            "References\n" + "".join(f"[{k}] A. Author, J. {k}.\n" for k in range(1, 200)))
    text = "Intro\n\n" + "Some words here. " * 400 + "\n\n" + text
    p = paperparse.parse(text)
    cs = candidates.candidates_broad(p)
    out = staged_3d.unglue(p, cs, staged_3d.reference_count(text))
    assert [(x["written"], x["value"], x["reference"]) for x in out] == [("1.55158", "1.55", 158)]


def test_reference_count_bare_list_and_unglue():
    body = "Results\n" + "text line\n" * 80 + "\n".join(f"{i} A. Author, J. Phys. {i} (2000)." for i in range(1, 41)) + "\n"
    assert staged_3d.reference_count(body) == 40
    parsed = {"units": [{"id": "T1r1", "kind": "row", "cells": [{"id": "T1r1c1", "text": "1.55158"}, {"id": "T1r1c2", "text": "0.275"}]},
                        {"id": "T1r2", "kind": "row", "cells": [{"id": "T1r2c1", "text": "1.48"}, {"id": "T1r2c2", "text": "1.20"}]},
                        {"id": "T1r3", "kind": "row", "cells": [{"id": "T1r3c1", "text": "1.51"}, {"id": "T1r3c2", "text": "1.22"}]}]}
    cands = [{"id": c, "kind": "cell", "values": [{"text": t, "num": t, "sig": "x"}]} for c, t in
             (("T1r1c1", "1.55158"), ("T1r1c2", "0.275"), ("T1r2c1", "1.48"), ("T1r2c2", "1.20"), ("T1r3c1", "1.51"), ("T1r3c2", "1.22"))]
    out = staged_3d.unglue(parsed, cands, 200)
    assert [(o["cell"], o["value"]) for o in out] == [("T1r1c1", "1.55")]        # 0.275: one extra digit is kept


# ------------------------------------------------------------------------------------------------ MAT-READ-3l
def test_members_and_index_lines(tmp_path):
    frozen = tmp_path / "frozen"
    (frozen / "Reading").mkdir(parents=True)
    (frozen / "order.json").write_text('[{"module": "A", "slots": {}}]')
    (frozen / "Reading" / "A.lean").write_text(
        "namespace A\n\n/-- a gap -/\nstructure Gap extends A.Base where\n  /-- the name -/\n  name : String\n  k : Nat := 0  -- count\n"
        "  deriving DecidableEq, Repr\n\n/-- a xc -/\ninductive Xc where\n  | scan | mggac\n  | other (n : Nat)\n  deriving DecidableEq, Repr\n\n"
        "/-- big -/\ninductive Big where\n" + "".join(f"  | constructor{i}\n" for i in range(40)) + "\ndef one : Nat := 1\nend A\n")
    w = libindex.Work(frozen, tmp_path / "work")
    rows = {x.split(" | ")[1]: x for x in w.index_lines(members=True).splitlines()}
    assert rows["A.Gap"].endswith("| fields: extends A.Base; name : String; k : Nat")
    assert rows["A.Xc"].endswith("| constructors: scan; mggac; other (n : Nat)")
    big = rows["A.Big"].split(" | ")[-1]
    assert len(big) <= libindex.MEMBERS_CAP and big.endswith("…")
    assert "constructors" not in rows["A.one"] and "fields" not in rows["A.one"]
    assert "constructors" not in w.index_lines()                       # the old callers see the old lines


def test_site_context_table_and_cap(tmp_path):
    r = staged_3d.Reader3d("2104.10991", TEXT, FakeLLM(), FakeWork(tmp_path), tag="S3dr1", run="r1", known=dict(KNOWN), labels={})
    row = r.site_context("T1r3")
    assert row.startswith("table 1: ") and "header: " in row and "MoS2" in row and "WS2" in row
    u = next(x for x in r.parsed["units"] if "lattice thermal" in x.get("text", ""))
    assert "larger gap" in r.site_context(u["id"])                     # the whole paragraph
    small = r.site_context(u["id"], cap=110)
    assert len(small) <= 110 and "lattice thermal" in small and "larger gap" not in small


def test_definer_sees_context_index_and_open_fields(tmp_path):
    class Definer(FakeLLM):
        def call(self, stage, model, content, *, msgs=None, max_tokens=None):
            p = msgs[0]["content"] if msgs else content
            self.prompts.append((stage, p))
            if stage == "s3g":
                return "```json\n[]\n```"
            return "```lean\nimport Organum\nnamespace W3n\nstructure Gap where\n  name : String\nend W3n\n```"
    fl = Definer()
    props = [{"pid": "p/r1|Gap", "paper": "p/r1", "name": "Gap", "slot": "property", "description": "a gap", "depends_on": [], "sites": ["S1", "S2"]}]
    sites = lambda pid: [("p/r1", "S1", "gap 1", "w1", [], "table 1: c\nheader: h\nrow"), ("p/r1", "S2", "gap 2", "w2", [], "table 1: c\nheader: h\nrow")]
    staged_new.group_and_define(props, sites, fl, FakeWork(tmp_path), "W3n", "core")
    p = next(p for s_, p in fl.prompts if s_ == "s3d")
    assert ("Other papers will reuse this word. Give it open fields (a name, formula or number) unless the concept is a closed set; "
            "list constructors only for a closed set.") in p
    assert "<index>\n" in p and "</index>" in p
    assert p.count("header: h") == 1 and "as under [p/r1 S1]" in p


def test_why_word():
    words = {"subject": "W3b.FunctionalSubject", "property": "W3b.ErrorStatistic", "conditions": "PUnit", "method": "Hasnip2014.Method"}
    assert staged_3d.why_word("PBE is not a constructor of Jana2021.MetaXc2021. FunctionalSubject takes that type", words) == ("subject", "W3b.FunctionalSubject")
    assert staged_3d.why_word("Hasnip2014.Method names only computed routes", words) == ("method", "Hasnip2014.Method")
    assert staged_3d.why_word("W3b.ErrorStatistic has no field; FunctionalSubject neither", words) == ("property", "W3b.ErrorStatistic")
    assert staged_3d.why_word("The Method is not stated", words) is None
    assert staged_3d.why_word("FunctionalSubjectWide is missing", words) is None


def test_widen_rewrites_only_the_given_up(tmp_path, monkeypatch):
    monkeypatch.delenv("ORG3D_DEFS", raising=False)

    class Writer(FakeLLM):
        def call(self, stage, model, content, *, msgs=None, max_tokens=None):
            p = msgs[0]["content"] if msgs else content
            if stage == "s3d":
                self.prompts.append((stage, p))
                name = re.search(r"exactly the word `(\w+)`", p).group(1)
                return f"```lean\nimport Organum\nnamespace W3n\nstructure {name} where\n  name : String\nend W3n\n```"
            out = super().call(stage, model, content, msgs=msgs)
            if stage == "s4" and "did not compile" not in p.split("\n", 1)[0]:
                got = json.loads(out.split("```json\n")[1].split("\n```")[0])
                for o in got:
                    wide = "BandGapXWide" in p
                    if o["item"] == "S6.v1" and not wide:
                        o.update(status="word not definable", why="W3n.BandGapX has no constructor for this gap")
                    if o["item"] == "S6.v2" and not wide:
                        o.update(status="word not definable", why="no unit fits")
                return "```json\n" + json.dumps(got) + "\n```"
            return out
    p = paperparse.parse(TEXT)
    q, _ = paperparse.recover(TEXT, p)
    labels = {c["id"]: {"label": "data", "votes": ["data"] * 3} for c in candidates.candidates_broad(q)}
    fl, work = Writer(), FakeWork(tmp_path)
    r = staged_3d.Reader3d("2104.10991", TEXT, fl, work, tag="S3dr1", run="r1", known=dict(KNOWN), labels=labels)
    r.stage2(); r.propose()
    r.apply_units({pid: WMK for pid in r.unit_proposals})
    r.apply_words({pid: ("W3n.BandGapX" if pid.endswith("BandGapX") else None) for pid in r.word_proposals})
    r.write_records()
    calls = len([1 for s_, _ in fl.prompts if s_ == "s4"])
    log = staged_3d.widen([r], fl, work, "W3n", "core", lambda a, b: None, state=tmp_path / "widen_state.json")
    assert log["writer_gave_up"] == 2 and [x["item"] for x in log["no_word_named"]] == ["S6.v2"]
    assert [(x["word"], x["new"], x["ok"], x["numbers"]) for x in log["words"]] == [("W3n.BandGapX", "W3n.BandGapXWide", True, ["2104.10991/r1 S6.v1"])]
    again = [p for s_, p in fl.prompts if s_ == "s4"][calls:]
    assert len(again) == 1 and re.findall(r"^  (\S+\.v\d+): ", again[0], re.M) == ["S6.v1"] and "W3n.BandGapXWide" in again[0]
    wide = next(p for s_, p in fl.prompts if s_ == "s3d")
    assert "has no constructor for this gap" in wide and "paragraph:" in wide
    r.build_records()
    st = {it["id"]: it["status"] for it in r.items}
    it = r.by_id()["S6.v1"]
    assert st["S6.v2"] == "word not definable" and it["widened"]["new"] == "W3n.BandGapXWide" and it["status"] is None
    assert it["s4_first"]["why"].startswith("W3n.BandGapX has") and any(x["item"] == "S6.v1" for x in r.records)


# ------------------------------------------------------------------------------------------------ MAT-READ-3m
def test_nearest_index_same_slot_then_helpers():
    text = ("namespace A\n\n/-- band gap of a solid -/\nstructure Gap where\n  src : Gap.Source\n  deriving DecidableEq\n"
            "instance : Organum.Property Gap := ⟨⟩\n\nnamespace Gap\n\n/-- where from -/\ninductive Source where\n  | pbe\nend Gap\n\n"
            + "".join(f"/-- unrelated number {i} -/\nstructure P{i} where\ninstance : Organum.Property P{i} := ⟨⟩\n\n" for i in range(60))
            + "/-- band gap of a solid, the subject -/\nstructure Solid where\ninstance : Organum.Subject Solid := ⟨⟩\n\n"
            "/-- the band gap constant -/\ndef gapK : Gap := ⟨.pbe⟩\n\nend A\n")
    lib = duplicates.Index([("M", text)])
    lines = "\n".join(f"Reading.M | {q} | {w['kind']} | Type | {w['doc']}" for q, w in lib.words.items())
    got = [x.split(" | ")[1] for x in staged_new.nearest_index(lines, lib, "property", "band gap of a solid").splitlines()]
    assert len(got) == 40 and got[0] == "A.Gap" and got[-1] == "A.Gap.Source"      # same slot first, then the helper type
    assert "A.gapK" in got and "A.Solid" not in got
    assert staged_new.nearest_index(lines, lib, "property", "band gap", n=1).split(" | ")[1] == "A.gapK"      # Gap and its helper need 2


def test_majority_vote():
    def s(word, alts=None):
        return {"n": {"words": {"property": word}, "alternatives": alts}}
    assert vote.majority([s("A.x"), s("A.y"), s("A.y")], "n", "property") == "A.y"
    assert vote.majority([s("A.z"), s("A.y", ["A.z"]), s("A.x", {"property": ["z"], "method": ["A.x"]})], "n", "property") == "A.z"
    assert vote.majority([s("A.z"), s("A.y"), s("A.x")], "n", "property") == "A.x"                       # by name
    assert vote.majority([s("@p/r1|New"), s("@p/r2|New"), s("A.a")], "n", "property") == "new:New"
    assert vote.majority([{}, s("A.q"), {}], "n", "property") == "A.q"
    assert vote.majority([{}, {}], "n", "property") is None


# ------------------------------------------------------------------------------------------------ MAT-READ-3q
def test_unstated_unit_is_not_written_and_dimensionless_is_a_pure_number(tmp_path):
    class Units(FakeLLM):
        def call(self, stage, model, content, *, msgs=None, max_tokens=None):
            out = super().call(stage, model, content, msgs=msgs)
            if stage != "s2":
                return out
            got = json.loads(out.split("```json\n")[1].split("\n```")[0])
            for o in got:
                if o["item"] == "S6.v1":
                    o["unit"] = "unstated"
                if o["item"] == "S6.v2":
                    o["unit"] = "Dimensionless"
            return "```json\n" + json.dumps(got) + "\n```"
    q, _ = paperparse.recover(TEXT, paperparse.parse(TEXT))
    labels = {c["id"]: {"label": "data", "votes": ["data"] * 3} for c in candidates.candidates_broad(q)}
    fl = Units()
    known = dict(KNOWN, **{"W3c.Dimensionless": {"symbols": ["1"], "dim": {}, "mant": 1, "exp": 0, "lib": False}})
    r = staged_3d.Reader3d("2104.10991", TEXT, fl, FakeWork(tmp_path), tag="S3dr1", run="r1", known=known, labels=labels)
    r.stage2(); r.propose()
    prompt = next(p for s_, p in fl.prompts if s_ == "s2")
    assert 'if no unit is stated anywhere, give unit\n"unstated"' in prompt and "a number\nwith no unit takes" not in prompt
    st = r.by_id()
    assert st["S6.v1"]["status"] == staged_3d.NO_UNIT and "no unit stated" in st["S6.v1"]["notes"]
    # the bare word is read as the known pure-number word (and then rejected, as before, because this sentence writes eV)
    assert [(x["item"], x["word"]) for x in r.dimless_rejected] == [("S6.v2", "W3c.Dimensionless")]
    assert all("S6.v1" not in p["sites"] for p in list(r.word_proposals.values()) + list(r.unit_proposals.values()))
    r.apply_words({pid: "W3n.BandGapX" for pid in r.word_proposals}); r.apply_units({pid: WMK for pid in r.unit_proposals})
    r.stage4(); r.stage5(); r.stage6()
    led = r.ledger()
    assert led["closes"] and led["numbers_by_status"][staged_3d.NO_UNIT] == 1


class IndexWork(FakeWork):
    """A library of 30 property words and 30 method words, as index lines and as Lean text."""
    NAMES = {"Property": [f"Lib.P{i}" for i in range(30)], "ObsMethod": [f"Lib.M{i}" for i in range(30)]}
    DOCS = {"Lib.P7": "band gap of a monolayer", "Lib.M3": "plane wave calculation"}

    def modules(self): return ["Lib"]

    def text(self, m):
        return "namespace Lib\n" + "".join(
            f"/-- {self.DOCS.get(q, 'unrelated thing')} -/\nstructure {q[4:]} where\ninstance : Organum.{cls} {q[4:]} := ⟨⟩\n\n"
            for cls, qs in self.NAMES.items() for q in qs) + "end Lib\n"

    def index_lines(self, members=False):
        return "\n".join(f"Reading.Lib | {q} | structure | Type | {self.DOCS.get(q, 'unrelated thing')}" for qs in self.NAMES.values() for q in qs)


def numbered(r, n):
    return [{"id": f"S1.v{i}", "unit": r.parsed["units"][0]["id"], "quote": "the monolayer band gap from a plane wave calculation", "cells": [],
             "values": [{"text": str(i)}], "kind": "data", "status": None} for i in range(1, n + 1)]


def reader_with_index(tmp_path):
    return staged_3d.Reader3d("2104.10991", TEXT, FakeLLM(), IndexWork(tmp_path), tag="S3dr1", run="r1", known=dict(KNOWN), labels={})


def test_index_keeps_the_nearest_lines_per_slot(tmp_path):
    r = reader_with_index(tmp_path)
    idx = r.work.index_lines()
    assert r.index_for(numbered(r, 2), idx) == idx                     # index_n None: the whole index, as before
    r.index_n = 3
    shown = r.index_for(numbered(r, 2), idx).splitlines()
    assert len(shown) == 6 and any("| Lib.P7 |" in x for x in shown) and any("| Lib.M3 |" in x for x in shown)
    assert shown == [x for x in idx.splitlines() if x in shown]        # the index's own order


def test_batches_stop_at_the_item_and_token_caps(tmp_path):
    r = reader_with_index(tmp_path)
    idx = r.work.index_lines()
    r.batch_tokens, r.batch_items = 30000, 5
    assert len(r.next_batch(numbered(r, 12), "", idx)) == 5
    r.batch_tokens = 1                                                  # nothing fits: still one part, never an empty call
    assert len(r.next_batch(numbered(r, 12), "", idx)) == 5


def test_stage2_prompt_has_the_constant_part_first(tmp_path):
    r = reader_with_index(tmp_path)
    head, tail = r.stage2_prompt("\nNew words proposed: X", numbered(r, 1), r.work.index_lines()).split(llm.CUT)
    assert "Unit words" in head and "<methods>" in head and "<numbers>" not in head and "Lib.P7" not in head
    assert tail.startswith("\nNew words proposed: X") and "Lib.P7" in tail and "S1.v1" in tail
