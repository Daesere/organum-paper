"""The replacement rule on made-up draws: python3 -m unittest test_freeze (from this folder)."""
import unittest

import freeze


def draw(*listed):
    """Made-up papers in drawn order: listed[i] is the number of claims the tagger would list."""
    return [{"id": f"W{i}", "claims_would_be": [f"c{i}.{k}" for k in range(n)]} for i, n in enumerate(listed)]


class Replacement(unittest.TestCase):
    def take(self, papers, n):
        self.asked = []
        kept, skipped = freeze.take(papers, lambda p: self.asked.append(p["id"]) or p["claims_would_be"], n)
        return [p["id"] for p, _ in kept], skipped

    def test_no_claim_is_replaced_by_the_next_in_the_draw(self):
        self.assertEqual(self.take(draw(2, 0, 3, 0, 0, 1, 2), 3), (["W0", "W2", "W5"], ["W1", "W3", "W4"]))
        self.assertEqual(self.asked, [f"W{i}" for i in range(6)])          # nothing past the third kept paper

    def test_nothing_to_skip(self):
        self.assertEqual(self.take(draw(1, 1, 1, 0), 3), (["W0", "W1", "W2"], []))

    def test_a_draw_with_too_few_is_refused(self):
        with self.assertRaises(ValueError):
            self.take(draw(1, 0, 0), 2)

    def test_one_listed_claim_is_scored_on_that_one(self):
        p = {"id": "W9"}
        freeze.freeze(p, ["only"], 0, 2)
        self.assertEqual((p["claims"], p["claims_listed"]), (["only"], 1))

    def test_two_of_many_in_abstract_order_and_repeatable(self):
        p, q = {"id": "W9"}, {"id": "W9"}
        claims = ["a", "b", "c", "d"]
        freeze.freeze(p, claims, 0, 2)
        freeze.freeze(q, claims, 0, 2)
        self.assertEqual(p["claims"], q["claims"])
        self.assertEqual(len(p["claims"]), 2)
        self.assertEqual(p["claims"], sorted(p["claims"], key=claims.index))


if __name__ == "__main__":
    unittest.main()
