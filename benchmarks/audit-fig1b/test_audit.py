"""The Fig. 1b audit's draw, outcomes and scoring on a made-up run: python3 -m unittest test_audit (from this folder)."""
import json
import random
import tempfile
import unittest
from pathlib import Path

import build
import score


def verdict(ok):
    return {"records": [], "theorem": {"faithful": ok}, "outside_records": []}


def make_run(root, n_papers=60, seed=1):
    """Papers with 2 scored claims each; outcomes drawn at random."""
    rnd = random.Random(seed)
    run = root / "run"
    papers = []
    for i in range(n_papers):
        pid = f"arXiv_2611_{i:05d}"
        cs = [f"claim {i}.{k}" for k in range(2)]
        papers.append({"id": pid, "claims": cs, "title": "t", "date": "2026-11-05", "abstract": "a", "doi": None})
        d = run / "papers" / pid
        d.mkdir(parents=True)
        status = rnd.choice(["full"] * 8 + ["refused", "failed"])
        cmap = [{"claim": c, "theorem": None if rnd.random() < 0.15 else f"{pid}_claim_{k}", "status": "proved"}
                for k, c in enumerate(cs)]
        (d / "result.json").write_text(json.dumps({"id": pid, "key": pid, "status": status, "claim_map": cmap}))
        if status == "full":
            (d / f"{pid}.lean").write_text("-- file")
            for name in ("judge.json", "judge-headline.json"):
                ps = [rnd.random() < 0.7 for _ in cs]
                (d / name).write_text(json.dumps({"claims": [{"claim": c, "verdict": verdict(p), "passes": p}
                                                             for c, p in zip(cs, ps)]}))
    (root / "papers.json").write_text(json.dumps({"papers": papers}))
    (run / "manifest.json").write_text(json.dumps({"setup": {"real": False}, "sessions": [{"papers_file": "../papers.json"}]}))
    return run


class Audit(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory()
        self.run = make_run(Path(self.t.name))
        self.cs = build.claims(self.run)

    def tearDown(self):
        self.t.cleanup()

    def test_outcomes_cover_every_scored_claim(self):
        self.assertEqual(len(self.cs), 120)
        for x in self.cs:
            if x["outcome"] == "accepted":
                self.assertTrue(x["gate"]["passes"] and x["headline"]["passes"] and x["entry"]["theorem"])
                self.assertEqual(x["result"]["status"], "full")

    def test_draw_sizes_one_item_per_paper_and_repeatable(self):
        items = build.draw(self.cs)
        acc = [x for x in items if x["outcome"] == "accepted"]
        rej = [x for x in items if x["outcome"] != "accepted"]
        self.assertEqual((len(acc), len(rej)), (25, 8))
        self.assertEqual(len({x["paper"] for x in items}), len(items))          # never two items from one paper
        self.assertTrue(all(x["outcome"].startswith("rejected by") and x["entry"]["theorem"] for x in rej))
        self.assertEqual([(x["paper"], x["pos"]) for x in items], [(x["paper"], x["pos"]) for x in build.draw(build.claims(self.run))])

    def test_few_accepted_takes_all(self):
        cs = [x for x in self.cs if x["outcome"] != "accepted" or x["paper"] < "arXiv_2611_00010"]
        items = build.draw(cs)
        n_acc_papers = len({x["paper"] for x in cs if x["outcome"] == "accepted"})
        self.assertEqual(sum(x["outcome"] == "accepted" for x in items), n_acc_papers)

    def test_score(self):
        items = build.draw(self.cs)
        answers = {f"{x['paper']}:{x['pos']}": {"verdict": "faithful" if i % 5 else "not faithful"} for i, x in enumerate(items)}
        r = score.score(self.cs, items, answers)
        acc = [x for x in items if x["outcome"] == "accepted"]
        self.assertEqual(r["precision_n"], 25)
        self.assertEqual(r["precision_k"], sum(answers[f"{x['paper']}:{x['pos']}"]["verdict"] == "faithful" for x in acc))
        self.assertEqual(r["accepted"], sum(x["outcome"] == "accepted" for x in self.cs))
        self.assertEqual(r["scored_claims"], 120)
        self.assertIn("Precision of accepted claims", score.report(r))

    def test_missing_answer_refused(self):
        with self.assertRaises(SystemExit):
            score.score(self.cs, build.draw(self.cs), {})

    def test_clopper_pearson_known_values(self):
        lo, hi = score.clopper_pearson(20, 25)
        self.assertAlmostEqual(lo, 0.593, places=3)
        self.assertAlmostEqual(hi, 0.932, places=3)
        self.assertEqual(score.clopper_pearson(25, 25)[1], 1.0)

    def test_second_auditor(self):
        items = build.draw(self.cs)
        ans = {f"{x['paper']}:{x['pos']}": {"verdict": "faithful"} for x in items}
        two = build.second(items)
        r = score.score(self.cs, items, ans, {k: {"verdict": "faithful"} for k in two})
        self.assertEqual((r["second"]["items"], r["second"]["agreement"]), (15, 1.0))

    def test_scrub_hides_other_papers(self):
        i = build.scrub({"src": "uses arXiv_2611_00003_word and arXiv_2611_00001_x"}, "arXiv_2611_00001")
        self.assertEqual(i["src"], "uses library_word and arXiv_2611_00001_x")


if __name__ == "__main__":
    unittest.main()
