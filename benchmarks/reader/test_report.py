"""The full-read figures on a made-up run: python3 -m unittest test_report (from this folder)."""
import json
import tempfile
import unittest
from pathlib import Path

import bound


def make(root, papers):
    """papers: (status, reader answers per claim, gate passes per claim, headline passes per claim)."""
    run = Path(root) / "run"
    (run / "papers").mkdir(parents=True)
    ids = [f"W{i}" for i in range(len(papers))]
    (run / "papers.json").write_text(json.dumps({"papers": [{"id": i} for i in ids]}))
    (run / "manifest.json").write_text(json.dumps({"setup": {"full": True}, "sessions": [{"papers_file": "papers.json"}]}))
    for pid, (status, answers, gate, head) in zip(ids, papers):
        d = run / "papers" / pid
        d.mkdir()
        claims = [f"claim {k}" for k in range(len(answers))]
        (d / "result.json").write_text(json.dumps({"status": status, "frozen": claims,
                                                   "claim_map": [{"claim": c, "status": s} for c, s in zip(claims, answers)]}))
        for name, ps in (("judge.json", gate), ("judge-headline.json", head)):
            (d / name).write_text(json.dumps({"claims": [{"claim": c, "passes": x} for c, x in zip(claims, ps)]}))
    return run


class FullRead(unittest.TestCase):
    def test_rates_alone_together_and_not_stated(self):
        with tempfile.TemporaryDirectory() as t:
            run = make(t, [("full", ["proved", "not stated"], [1, 1], [1, 0]),
                           ("full", ["proved", "proved"], [0, 1], [1, 1]),
                           ("failed", ["", ""], [0, 0], [0, 0])])
            self.assertEqual(bound.pass_sequence(run), [0.5, 0.5, 0.0])
            self.assertAlmostEqual(bound.alone(run, "gate"), 0.5)
            self.assertAlmostEqual(bound.alone(run, "headline"), 0.5)
            self.assertEqual(bound.not_stated(run), (1, 6))


if __name__ == "__main__":
    unittest.main()
