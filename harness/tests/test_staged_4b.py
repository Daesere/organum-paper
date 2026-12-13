"""MAT-READ-4b: labels override the block, and the block vote. No model call."""
import json
import re

from organum_harness import llm, staged_4b
from test_staged_3d import KNOWN, TEXT, FakeLLM, FakeWork
from test_staged_4a import EV, reader as reader4a

META, MGGAC, SCAN = "Lib.MetaGGA", "Lib.MGGAC", "Lib.SCAN"


def block(bid, **over):
    d = {"block": bid, "source": "this paper", "obtained": "computed", "method": META, "conditions": "Lib.Cond", "unit": EV, "symbol": "eV",
         "unit_from": "item", "rows": "", "columns": "method", "row_words": {}, "column_words": {"MGGAC": MGGAC, "SCAN": SCAN}, "new": []}
    return dict(d, **over)


def item(cid="T1r2c3"):
    return {"id": f"{cid}.v1", "unit": "S1", "cells": [cid], "notes": [], "kind": "data", "status": None, "values": [{"text": "1", "num": "1"}]}


def reader(tmp_path, m=None, columns=None):
    r = staged_4b.Reader4b("2104.10991", TEXT, m or FakeLLM(), FakeWork(tmp_path), tag="S4br1", run="r1", known=dict(KNOWN), labels={})
    cells = columns or {}
    r.named_cell = lambda cid: ({"id": cid, "row": "MAE", "column": cells[cid]}, "") if cid in cells else None
    r.block_id = lambda uid: "T1"
    return r


def test_the_column_label_overrides_the_block_method(tmp_path):
    r = reader(tmp_path, columns={"T1r2c3": "MGGAC", "T1r2c4": "rMGGAC (this work)", "T1r2c5": "MGGAC"})
    a, b, c = item("T1r2c3"), item("T1r2c5"), item("T9r9c9")
    r.merge_block(a, {"item": a["id"], "block": "T1", "words": {"subject": "Lib.Mat", "property": "Lib.Mat"}}, {"T1": block("T1")})
    r.merge_block(b, {"item": b["id"], "block": "T1", "words": {"method": META}}, {"T1": block("T1")})   # the label wins over the number too
    r.merge_block(c, {"item": c["id"], "block": "T1", "words": {}}, {"T1": block("T1")})                  # no label: the block's value
    assert a["s2"]["words"]["method"] == b["s2"]["words"]["method"] == MGGAC and c["s2"]["words"]["method"] == META
    assert a["label_words"] == {"method": "MGGAC"}


def test_lookup_of_labels():
    words = {"MGGAC": MGGAC, "rMGGAC": "Lib.R"}
    assert staged_4b.lookup(words, "rMGGAC") == "Lib.R" and staged_4b.lookup(words, "MGGAC") == MGGAC
    assert staged_4b.lookup(words, "Band gap MGGAC (eV)") == MGGAC and staged_4b.lookup(words, "SCAN") is None
    assert staged_4b.lookup(words, "rMGGAC (eV)") is None            # contains both listed labels: neither is taken


def test_the_vote_takes_the_majority_and_ties_keep_the_first():
    s = [{"T1": block("T1", unit="unstated", method="A")}, {"T1": block("T1", method="B")},
         {"T1": block("T1", method="C", column_words={"MGGAC": MGGAC, "SCAN": "Lib.Other"})}]
    voted, how = staged_4b.vote(s, "T1")
    assert voted[0]["unit"] == EV and voted[0]["method"] == "A" and voted[0]["column_words"]["SCAN"] == SCAN
    assert how == {"unanimous": False, "differ": ["column_words", "method", "unit"], "counts": [1, 1, 1]}
    voted, how = staged_4b.vote([{"T1": block("T1")}] * 3, "T1")
    assert how["unanimous"] and voted[0]["method"] == META
    split = {"P4.1": block("P4.1"), "P4.2": block("P4.2", source="[cite R1]", obtained="copied")}
    voted, how = staged_4b.vote([{"P4": block("P4")}, split, split], "P4")
    assert [x["block"] for x in voted] == ["P4.1", "P4.2"] and voted[1]["obtained"] == "copied" and how["differ"] == ["number of sub-blocks"]
    assert staged_4b.entries_of({"T10": block("T10"), "T1b": block("T1b")}, "T1") == [block("T1b")]


class VoteLLM(FakeLLM):
    """The block samples give the units unstated, eV, eV; the numbers sample answers subject and property only."""
    def call(self, stage, model, content, *, msgs=None, max_tokens=None):
        p = msgs[0]["content"] if msgs else content
        self.prompts.append((stage, p))
        bids = re.findall(r"^\[block (\S+)\]", p, re.M)
        if "Give the block decisions only" in p:
            n = sum("Give the block decisions only" in q for _, q in self.prompts) % 3
            return "```json\n" + json.dumps({"blocks": [block(b, unit="unstated" if n == 1 else EV) for b in bids]}) + "\n```"
        ids = re.findall(r"^  (\S+\.v\d+): \"", p.split("<numbers>")[1], re.M)
        return "```json\n" + json.dumps({"numbers": [{"item": i, "role": "observation", "what": "w",
                                                      "words": {"subject": "Lib.Mat", "property": "Lib.Mat"}} for i in ids]}) + "\n```"


def test_three_block_samples_then_one_numbers_sample(tmp_path):
    m = VoteLLM()
    probe = reader4a(tmp_path, FakeLLM())
    labels = {c["id"]: {"label": "data", "votes": ["data"] * 3} for c in probe.cands}
    r = staged_4b.Reader4b("2104.10991", TEXT, m, FakeWork(tmp_path), tag="S4br1", run="r1", known=dict(KNOWN), labels=labels)
    r.stage2()
    kinds = ["blocks" if "Give the block decisions only" in p else "numbers" for _, p in m.prompts]
    assert kinds == ["blocks"] * 3 + ["numbers"]
    heads = {p.split(llm.CUT)[0] for _, p in m.prompts}
    assert len(heads) == 1 and "<index>" in heads.pop()              # one constant part, read from the cache by all four
    live = [it for it in r.items if it["kind"] == "data" and it["values"]]
    assert all(it["s2"]["unit"] == EV for it in live) and r.log["counts"]["blocks_not_unanimous"] == r.log["counts"]["blocks_voted"] > 0
    assert len(r.log["block_votes"][r.block_id(live[0]["unit"])]["samples"]) == 3
