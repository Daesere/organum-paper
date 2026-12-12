"""Reader3d (MAT-READ-3d) end to end with a stubbed model and compiler: no model call, no Lean."""
import json
import re
from pathlib import Path

from organum_harness import staged_3d, staged_3c, paperparse, candidates, llm, staged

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
    def index_lines(self): return "Reading.Lib | Lib.Mat | structure [fills subject] | Type | a material\nReading.Lib | Lib.Calc | structure [fills method] | Type | a calc"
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
        if stage == "s4":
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
    fix = [p for s_, p in fl.prompts if s_ == "s4" and "did not compile" in p.split("\n", 1)[0]]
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
