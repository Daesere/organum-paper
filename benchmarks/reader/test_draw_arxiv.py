"""Fig. 1b's pieces on made-up data, with no network and no model call: python3 -m unittest test_draw_arxiv
(from this folder). The arXiv draw, the claim rule, the served-model stop and the report's frame lines."""
import json
import tempfile
import unittest
from pathlib import Path

import draw_arxiv
import freeze
import llm
import report

ATOM = """<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom" xmlns:arxiv="http://arxiv.org/schemas/atom"
      xmlns:opensearch="http://a9.com/-/spec/opensearch/1.1/">
  <opensearch:totalResults>2</opensearch:totalResults>
  <entry>
    <id>http://arxiv.org/abs/2612.00002v2</id><published>2026-12-03T10:00:00Z</published>
    <title>A  title</title><summary>{words}</summary>
    <arxiv:primary_category term="astro-ph.EP"/><arxiv:comment>12 pages</arxiv:comment>
    <arxiv:doi>10.1000/X.1</arxiv:doi>
  </entry>
  <entry>
    <id>http://arxiv.org/abs/2612.00001v1</id><published>2026-12-02T10:00:00Z</published>
    <title>Cross</title><summary>short</summary><arxiv:primary_category term="hep-ex"/>
  </entry>
</feed>""".format(words=" ".join(["w"] * 160))

LONG = " ".join(["w"] * 160)


def row(i, cat, **k):
    return {"arxiv": f"2612.{i:05d}", "url": "", "title": f"t{i}", "abstract": LONG, "published": "2026-12-05",
            "primary": cat, "comment": "", "doi": None, **k}


class Parse(unittest.TestCase):
    def test_entries(self):
        total, rows = draw_arxiv.entries(ATOM.encode())
        self.assertEqual(total, 2)
        self.assertEqual([r["arxiv"] for r in rows], ["2612.00002", "2612.00001"])     # version dropped
        self.assertEqual((rows[0]["primary"], rows[0]["published"], rows[0]["title"], rows[0]["doi"]),
                         ("astro-ph.EP", "2026-12-03", "A title", "10.1000/X.1"))

    def test_norm(self):
        self.assertEqual(draw_arxiv.norm_arxiv("arXiv:2612.01234v3"), "2612.01234")
        self.assertEqual(draw_arxiv.norm_arxiv("2612.01234"), "2612.01234")
        self.assertEqual(draw_arxiv.norm_doi("https://doi.org/10.1/AB"), "10.1/ab")


class Draw(unittest.TestCase):
    def run_draw(self, lists, n, seen=(set(), set(), set()), no_latex=()):
        def list_fn(c, window, pages):
            pages.append({"category": c, "start": 0, "sha256": "x"})
            return list(lists[c]), f"q {c}"

        def latex_fn(r, lake):
            return ("no_latex", {"tier": "pdfConverted"}) if r["arxiv"] in no_latex else (None, {"tier": "latexSource"})
        return draw_arxiv.draw(list(lists), ("2026-12-01", "2026-12-21"), 7, n, None, seen, list_fn, latex_fn)

    def test_round_robin_rules_and_funnel(self):
        lists = {"a": [row(1, "a"), row(2, "b"), row(3, "a", comment="This paper has been withdrawn"),
                       row(4, "a", abstract="too short"), row(5, "a", published="2026-11-30"), row(6, "a"), row(7, "a")],
                 "b": [row(11, "b"), row(12, "b"), row(13, "b")]}
        out = self.run_draw(lists, 4, seen=({"arXiv_2612_00006"}, set(), set()), no_latex={"2612.00012"})
        cats = [p["category"] for p in out["papers"]]
        self.assertEqual(cats, ["a", "b", "a", "b"])                     # one from each in turn
        ids = {p["id"] for p in out["papers"]}
        for bad in ("2612.00002", "2612.00003", "2612.00004", "2612.00005", "2612.00006", "2612.00012"):
            self.assertNotIn(draw_arxiv.pid(bad), ids)
        f = out["funnel"]
        self.assertEqual(f["a"]["drawn"] + f["b"]["drawn"], 4)
        a_out = sum(f["a"][k] for k in draw_arxiv.REASONS) + f["a"]["drawn"] + f["a"]["not_reached"]
        self.assertEqual(a_out, f["a"]["listed"])                        # every listed paper accounted for
        self.assertTrue(all(p["arxiv"].endswith("v1") for p in out["papers"]))
        import read
        self.assertTrue(all(read.key_of(p) == p["id"] for p in out["papers"]))     # folder name = id

    def test_same_seed_same_draw(self):
        lists = {"a": [row(i, "a") for i in range(1, 30)], "b": [row(i, "b") for i in range(40, 70)]}
        self.assertEqual(self.run_draw(lists, 10)["papers"], self.run_draw(lists, 10)["papers"])

    def test_exhausted_frame_is_refused(self):
        with self.assertRaises(SystemExit):
            self.run_draw({"a": [row(1, "a")]}, 3)

    def test_used_papers_found(self):
        with tempfile.TemporaryDirectory() as t:
            b = Path(t)
            (b / "dev.json").write_text(json.dumps({"papers": [{"id": "W1", "arxiv": "2101.00001", "doi": "https://doi.org/10.1/A"}]}))
            (b / "runs" / "fig1" / "papers" / "W2").mkdir(parents=True)
            ids, arx, dois = draw_arxiv.used(b)
            self.assertEqual((ids, arx, dois), ({"W1", "W2"}, {"2101.00001"}, {"10.1/a"}))


class ClaimRule(unittest.TestCase):
    def test_rule(self):
        keep = freeze.RULES["numbers-or-comparisons"]
        for c in ("The gap is 1.12 eV.", "Our fit outperforms earlier ones.", "A threefold rise.", "Rates fell below 5%."):
            self.assertTrue(keep(c), c)
        for c in ("Cu2O films are stable.", "We present a new method.", "H2 forms on the surface."):
            self.assertFalse(keep(c), c)

    def test_full_read_keeps_every_listed_claim_but_scores_kept_ones(self):
        p = {"id": "arXiv:1"}
        freeze.freeze(p, ["We present a method.", "The gap is 1.1 eV.", "It is 2 times faster."], 0, 2,
                      "numbers-or-comparisons")
        self.assertEqual(p["claims_all"], ["We present a method.", "The gap is 1.1 eV.", "It is 2 times faster."])
        self.assertEqual(p["claims"], ["The gap is 1.1 eV.", "It is 2 times faster."])
        self.assertEqual((p["claims_listed"], p["claims_kept_by_rule"]), (3, 2))

    def test_rule_all_is_fig1s_freeze(self):
        p, q = {"id": "W9"}, {"id": "W9"}
        freeze.freeze(p, ["a", "b", "c"], 0, 2)
        freeze.freeze(q, ["a", "b", "c"], 0, 2, "all")
        self.assertEqual(p, q)
        self.assertNotIn("claims_kept_by_rule", p)


class Stub(llm.LLM):
    def __init__(self, served, log):
        self.route, self.effort, self.max_tokens = "sub", "high", 0
        self.served, self.mismatch_log = served, Path(log) if log else None
        import threading
        self.stop, self.lock, self.stop_reason = threading.Event(), threading.Lock(), None

    def _sub(self, model, system, turns):
        return "reply", {"output_tokens": 1, "served_model": self.served}


class Served(unittest.TestCase):
    def test_locked_model_alone_passes(self):
        self.assertEqual(Stub(["claude-opus-5-5"], None).call("claude-opus-5-5", "s", [])[0], "reply")

    def test_another_model_stops_logs_and_blocks_restart(self):
        with tempfile.TemporaryDirectory() as t:
            log = Path(t) / "served-mismatch.jsonl"
            c = Stub(["claude-opus-5", "claude-opus-5-5"], log)
            with self.assertRaises(llm.ServedModelMismatch):
                c.call("claude-opus-5-5", "s", [])
            with self.assertRaises(llm.ServedModelMismatch):         # the rest of the run stops too
                c.call("claude-opus-5-5", "s", [])
            self.assertTrue(issubclass(llm.ServedModelMismatch, llm.UsageLimit))
            rec = json.loads(log.read_text())
            self.assertEqual((rec["asked"], rec["served"]), ("claude-opus-5-5", ["claude-opus-5", "claude-opus-5-5"]))
            with self.assertRaises(SystemExit):                       # nothing starts while the log is there
                llm.LLM("openrouter", mismatch_log=log)

    def test_openrouter_string(self):
        with self.assertRaises(llm.ServedModelMismatch):
            Stub("openai/other", None).call("openai/gpt-6.3-astra", "s", [])


class Lock(unittest.TestCase):
    """read.py's --real guard on a Fig. 1b lock: the draw's script, categories and window and the claim rule."""
    def guard(self, **change):
        import read
        setup = {"judge_prompt": "j", "tagger_prompt": "t", "tagger_model": "m", "claim_seed": 0}
        env = {"client": "c", "python": "p", "lean": "l", "client_path": None, "code_dirty": False, "repo_dirty": False}
        cf = {"n_claims": 2, "n_papers": 1, "n_drawn": 2, "tagger_prompt": "t", "tagger_model": "m", "seed": 0,
              "claim_rule": "numbers-or-comparisons"}
        drawn = {"seed": 5, "script": "draw_arxiv.py", "categories": ["a"], "window": ["2026-12-01", "2026-12-21"],
                 "claims_frozen": cf, "papers": [{"id": "x", "claims": ["c"]}]}
        drawn.update(change)
        frozen = {"setup": setup, "client": "c", "python": "p", "lean": "l", "client_path": None,
                  "headline_judge": {"prompt": "j"}, "library_start_files": ["Core"],
                  "draw": {"seed": 5, "n": 1, "drawn": 2, "script": "draw_arxiv.py", "categories": ["a"],
                           "window": ["2026-12-01", "2026-12-21"]},
                  "claims": {"n_claims": 2, "rule": "numbers-or-comparisons"}}
        with tempfile.TemporaryDirectory() as t:
            (Path(t) / "lock.json").write_text(json.dumps(frozen))
            (Path(t) / "papers.json").write_text(json.dumps(drawn))
            read.frozen_guard(setup, env, ["Core"], str(Path(t) / "papers.json"), True, str(Path(t) / "lock.json"))

    def test_matching_lock_passes(self):
        self.guard()

    def test_other_window_category_or_rule_refused(self):
        for change in ({"window": ["2026-12-01", "2026-12-22"]}, {"categories": ["b"]},
                       {"claims_frozen": {"n_claims": 2, "n_papers": 1, "n_drawn": 2, "tagger_prompt": "t",
                                          "tagger_model": "m", "seed": 0}}):
            with self.assertRaises(SystemExit):
                self.guard(**change)


class Report(unittest.TestCase):
    def test_frame_and_served_lines(self):
        with tempfile.TemporaryDirectory() as t:
            d = Path(t)
            (d / "papers.json").write_text(json.dumps({
                "script": "draw_arxiv.py", "window": ["2026-12-01", "2026-12-21"], "seed": 7,
                "funnel": {"a": {"listed": 5, "no_latex": 1, "drawn": 4}}, "skipped_no_claim_count": 1,
                "claims_frozen": {"claim_rule": "numbers-or-comparisons", "claim_rule_text": "r", "claims_listed": 9,
                                  "claims_kept_by_rule": 6, "papers_tagged": 4, "papers_with_none_kept": 1,
                                  "papers_with_none_listed": 0}}))
            (d / "papers" / "P1").mkdir(parents=True)
            (d / "papers" / "P1" / "reader1.json").write_text(json.dumps(
                {"model": "m", "usage": {"served_model": ["m", "n"]}}))
            lines = "\n".join(report.frame_lines(d, {"papers_file": "papers.json"}) + report.served_lines(d))
            self.assertIn("| a | 5 |", lines)
            self.assertIn("6 of 9 listed claim sentences kept", lines)
            self.assertIn("served by any other model too: 1", lines)


if __name__ == "__main__":
    unittest.main()
