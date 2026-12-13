"""MAT-READ-4a: blocks, units from the text, ranges and bounds, the over-100k price and eV/atom. No model call."""
import json
import re
import subprocess
from pathlib import Path

import pytest

from organum_harness import llm, staged_3c, staged_3d, staged_4a
from test_staged_3d import KNOWN, TEXT, FakeLLM, FakeWork

EV = "Organum.Materials.U.eV"


class BlockLLM(FakeLLM):
    """Stage 2 answers every block with one decision; the first number of a call is a range up to the second, the third a bound."""
    def call(self, stage, model, content, *, msgs=None, max_tokens=None):
        p = msgs[0]["content"] if msgs else content
        self.prompts.append((stage, p))
        bids = re.findall(r"^\[block (\S+)\]", p, re.M)
        ids = re.findall(r"^  (\S+\.v\d+): \"", p.split("<numbers>")[1], re.M)
        blocks = [{"block": b, "source": "[cite R80]", "obtained": "copied", "method": "Lib.Calc", "conditions": "Lib.Cond", "unit": EV,
                   "symbol": "eV", "unit_from": "text", "rows": "materials", "columns": "methods", "new": []} for b in bids]
        nums = [{"item": i, "role": "observation", "what": "a gap", "words": {"subject": "Lib.Mat", "property": "Lib.Mat"}} for i in ids]
        nums[0].update(extent="range", to=ids[1])
        nums[2].update(extent="below", words={"subject": "Lib.Mat", "property": "Lib.Mat", "method": "PUnit"})
        return "```json\n" + json.dumps({"blocks": blocks, "numbers": nums}) + "\n```"


def reader(tmp_path, m):
    probe = staged_3d.Reader3d("2104.10991", TEXT, FakeLLM(), FakeWork(tmp_path), tag="S3dr1", run="r1", known=dict(KNOWN), labels={})
    labels = {c["id"]: {"label": "data", "votes": ["data"] * 3} for c in probe.cands}
    return staged_4a.Reader4a("2104.10991", TEXT, m, FakeWork(tmp_path), tag="S4ar1", run="r1", known=dict(KNOWN), labels=labels)


def test_one_decision_per_block(tmp_path):
    m = BlockLLM()
    r = reader(tmp_path, m)
    r.stage2()
    live = [it for it in r.items if it["kind"] == "data" and it["values"]]
    first, second, third, fourth = live[:4]
    assert fourth["s2"]["words"] == {"subject": "Lib.Mat", "property": "Lib.Mat", "method": "Lib.Calc", "conditions": "Lib.Cond"}
    assert fourth["s2"]["unit"] == EV and fourth["unit_from"] == "text" and "unit_from: text" in fourth["notes"]
    assert third["s2"]["words"]["method"] == "PUnit"                         # what differs wins
    assert first["range_to"] == second["id"] and second["condition_of"] == first["id"] and second["range_end"]
    assert fourth["block"]["source"] == "[cite R80]" and fourth["block"]["obtained"] == "copied"
    table = [it for it in live if r.units[it["unit"]]["kind"] == "row"]
    assert {r.block_id(it["unit"]) for it in table} == {r.units[it["unit"]]["table"] for it in table}
    line = r._words_line(dict(first, unit_word=EV))
    assert "its block: source: [cite R80]; obtained: copied" in line and "range up to" in line
    head, tail = m.prompts[0][1].split(llm.CUT)
    assert "[block " not in head and "[block " in tail


def test_blocks_are_not_split_across_calls(tmp_path):
    r = reader(tmp_path, BlockLLM())
    live = [it for it in r.items if it["kind"] == "data" and it["values"]]
    r.batch_items = 2
    calls = r.block_batches(live)
    seen = [{r.block_id(it["unit"]) for it in c} for c in calls]
    assert sum(len(c) for c in calls) == len(live) and all(not a & b for i, a in enumerate(seen) for b in seen[i + 1:])


def test_range_and_bound_records(tmp_path):
    r = reader(tmp_path, BlockLLM())
    r.stage2()
    live = [it for it in r.items if it["kind"] == "data" and it["values"]]
    ans = {"types": {s: "PUnit" for s in "SPCM"}, "unit": {"word": EV}, "obs_kind": "simulation"}
    live[0]["values"], live[1]["values"] = [{"text": "2.0", "num": "2.0"}], [{"text": "1.5", "num": "1.5"}]
    lo = dict(live[0], unit_word=EV)
    assert r.make_record(lo, ans, 1) is None                        # an upper end below the lower one: no record
    live[1]["values"] = [{"text": "2.55", "num": "2.55"}]
    rec = r.make_record(lo, ans, 1)
    assert (rec["v"], rec["hi_v"], rec["unit_expr"]) == (200, 255, f"({EV} (-2))")
    assert rec["extent"] == "range" and rec["obs_kind"] == "copy" and rec["source_note"] == "[cite R80]"
    assert f"extent := .range ⟨{rec['hi_v']}⟩ }}" in r.record_body(rec)
    said = r.fields_of(rec)
    assert f"value between {rec['number']} and {rec['hi']} " in said and "source: [cite R80]" in said
    assert r.digits_ok(rec, f"from {rec['number']} to {rec['hi']} eV") and not r.digits_ok(rec, f"{rec['number']} eV")
    bound = r.make_record(dict(live[2], unit_word=EV), ans, 2)
    assert bound["extent"] == "below" and "extent := .below }" in r.record_body(bound) and "value below " in r.fields_of(bound)
    exact = r.make_record(dict(live[3], unit_word=EV), ans, 3)
    assert "extent" not in exact and "extent" not in r.record_body(exact)


def test_lean_accepts_the_four_extents(tmp_path):
    body = "import Organum\nopen Organum\n" + "".join(
        f"def r{i} : Obs PUnit PUnit PUnit PUnit (Materials.U.eV (-1)) :=\n  {{ id := ⟨{i}⟩, subject := ⟨⟩, property := ⟨⟩, conditions := ⟨⟩,"
        f" method := ⟨⟩, value := ⟨15⟩, source := ⟨1⟩, kind := .copy, derivedFrom := []{e} }}\n"
        for i, e in enumerate(["", ", extent := .range ⟨20⟩", ", extent := .below", ", extent := .above"])) + \
        "example : r0.extent = .exact ∧ r1.extent = .range ⟨20⟩ := by decide\n"
    f = tmp_path / "Extent.lean"
    f.write_text(body)
    p = subprocess.run(["lake", "env", "lean", str(f)], cwd=Path(__file__).resolve().parents[2], capture_output=True, text=True, timeout=600)
    assert p.returncode == 0, p.stdout + p.stderr


def test_long_prompts_cost_haiku_five_times_more():
    short = {"input_tokens": 0, "output_tokens": 1000, "cache_write_tokens": 100_000, "cache_read_tokens": 0}
    long = dict(short, cache_write_tokens=100_001)
    assert llm.usd(llm.HAIKU, long) == pytest.approx(5 * llm.usd(llm.HAIKU, short), rel=1e-4)
    assert llm.usd(llm.SONNET, long) == pytest.approx(llm.usd(llm.SONNET, short), rel=1e-4)
    m = llm.LLM(None)
    for n in (150_000, 1_000):                              # priced call by call, not from the average
        m._add("s2", llm.HAIKU, {"input_tokens": n})
    assert m.cost() == pytest.approx(150_000 * 0.5e-6 + 1_000 * 0.1e-6)
    assert llm.snapshot_cost(llm.merge_snapshots([m.snapshot(), m.snapshot()])) == pytest.approx(2 * m.cost())


def test_ev_per_atom_is_not_per_mole():
    known = staged_3c.known_units([])
    rec = {"number": "0.25", "v": 25, "unit_expr": "(Organum.Materials.U.eVPerAtom (-2))"}
    assert staged_3c.unit_error(rec, "the energy is 0.25 eV/atom here", "", known) == "ok"
    assert staged_3c.unit_error(rec, "the energy is 0.25 meV/atom here", "", known) == "wrong"
    assert staged_3c.unit_error(rec, "the energy is 0.25 eV here", "", known) == "wrong"
