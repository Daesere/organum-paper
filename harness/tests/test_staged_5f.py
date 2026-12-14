"""MAT-READ-5f: a block's unit is "unstated" only when no sample gives one, and stage 4 splits a batch whose definitions are too
long instead of cutting them. No model call."""
from organum_harness import staged_3d, staged_4b


def samples(*units):
    return [{"T3": {"block": "T3", "unit": u, "symbol": f"s:{u}"}} for u in units]


def voted(*units):
    (d,), how = staged_4b.vote(samples(*units), "T3")
    return d, how


def test_one_sample_with_a_unit_beats_two_unstated():
    d, how = voted("eV", "unstated", "unstated")
    assert d["unit"] == "eV" and d["symbol"] == "s:eV" and how["differ"] == ["unit"]
    assert voted("unstated", None, "eV")[0]["unit"] == "eV"


def test_the_majority_of_the_samples_that_give_a_unit():
    assert voted("meV", "eV", "eV")[0]["unit"] == "eV"
    assert voted("unstated", "meV", "eV")[0]["unit"] == "meV"          # a tie keeps the first
    assert voted("unstated", "unstated", "unstated")[0]["unit"] == "unstated"


class FakeModel:
    def __init__(self):
        self.prompts = []

    def json(self, stage, model, prompt):
        self.prompts.append(prompt)
        return []


class FakeWork:
    def slot_map(self):
        return {}


def reader(sizes: dict, limit: int):
    """A reader whose definitions are one line of `sizes[word]` characters per word."""
    r = staged_3d.Reader3d.__new__(staged_3d.Reader3d)
    r._defs = {w: ("M", "x" * n + f" end{w[-1]}") for w, n in sizes.items()}
    r.defs_limit, r.methods, r.m, r.work = limit, "", FakeModel(), FakeWork()
    r.unit_block = r.unit_context = lambda *a: ""
    r._caption_of = lambda uid: ""
    r._words_line = lambda it: f"  NUMBER {it['id']}"
    return r


def number(i, word):
    return {"id": f"n{i}", "unit": f"u{i}", "kind": "data", "status": None, "unit_word": "U", "s2": {"words": {"subject": word}}}


def test_a_batch_with_long_definitions_is_split_and_nothing_is_cut():
    r = reader({"W.a": 20000, "W.b": 20000, "W.c": 50000}, limit=30000)
    items = [number(1, "W.a"), number(2, "W.a"), number(3, "W.b"), number(4, "W.c")]
    r.items = items
    assert [[it["id"] for it in p] for p in r.by_definitions(items, r.slot_words)] == [["n1", "n2"], ["n3"], ["n4"]]
    r.write_records()
    first, second, third = r.m.prompts
    assert "enda" in first and "endb" not in first and "NUMBER n2" in first and "NUMBER n3" not in first
    assert "endb" in second and "enda" not in second
    assert "endc" in third and len(third) > 50000                      # a number alone past the limit keeps all of it


def test_short_definitions_keep_the_batch_whole():
    r = reader({"W.a": 100, "W.b": 100}, limit=30000)
    items = [number(1, "W.a"), number(2, "W.b")]
    assert len(r.by_definitions(items, r.slot_words)) == 1
