"""Unit tests of bound.py on made-up counts: python3 -m unittest test_bound (from this folder)."""
import math
import random
import unittest

import bound


class Bound(unittest.TestCase):
    def test_clopper_pearson_known_values(self):
        self.assertAlmostEqual(bound.cp_upper(0, 60), 1 - 0.025 ** (1 / 60), places=9)     # closed form for k = 0
        self.assertAlmostEqual(bound.cp_lower(60, 60), 0.025 ** (1 / 60), places=9)
        self.assertAlmostEqual(bound.cp_upper(2, 60), 0.1153, places=4)
        self.assertAlmostEqual(bound.cp_lower(95, 114), 0.7520, places=4)
        self.assertEqual(bound.cp_lower(0, 10), 0.0)
        self.assertEqual(bound.cp_upper(10, 10), 1.0)

    def test_95_of_114_with_2_of_60_missed(self):
        # independent reads: (0.7520 - 0.1153) / (1 - 0.1153) = 0.7197
        self.assertAlmostEqual(bound.bound(bound.cp_lower(95, 114), bound.cp_upper(2, 60)), 0.72, places=2)
        xs = [1] * 95 + [0] * 19
        random.Random(1).shuffle(xs)
        r = bound.summary(xs, 2, 60)
        self.assertAlmostEqual(r["bound_if_claims_independent"], 0.72, places=2)
        self.assertAlmostEqual(r["P_lo_azuma_hoeffding"], 95 / 114 - (math.log(40) / 228) ** 0.5, places=4)
        self.assertLess(r["P_lo_azuma_hoeffding"], 95 / 114)
        self.assertLess(r["P_lo_confidence_sequence_reference"], 95 / 114)

    def test_formula(self):
        self.assertAlmostEqual(bound.bound(0.8, 0.0), 0.8)
        self.assertAlmostEqual(bound.bound(0.8, 0.5), 0.6)
        self.assertLess(bound.bound(0.1, 0.5), 0)            # negative stays negative

    def test_all_pass_no_miss(self):
        r = bound.summary([1] * 114, 0, 60)
        self.assertGreater(r["bound"], 0.85)        # Azuma-Hoeffding at n = 114 gives 1 - 0.127 before the plants

    def test_azuma_on_papers_with_two_frozen_claims(self):
        xs = [1, 0.5, 1, 0, 1]                      # 5 papers; 7 of 10 frozen claims pass
        r = bound.summary(xs, 0, 60, (7, 10))
        self.assertAlmostEqual(r["P_lo_azuma_hoeffding"], max(0.0, 0.7 - math.sqrt(math.log(40) / 10)), places=4)
        self.assertEqual((r["papers"], r["frozen_claims"], r["claims_passed"]), (5, 10, 7))
        self.assertEqual(bound.azuma_lower([]), 0.0)
        self.assertEqual(bound.azuma_lower([0, 0.5]), 0.0)          # never below 0

    def test_primary_pass_rate_interval_and_miss_rate(self):
        r = bound.primary([1] * 30 + [0.5] * 12 + [0] * 18, 3, 60)          # mean 36/60 = 0.6
        w = math.sqrt(math.log(40) / 120)
        self.assertEqual((r["papers"], r["pass_rate"], r["missed_by_both"], r["miss_rate"]), (60, 0.6, 3, 0.05))
        self.assertAlmostEqual(r["interval_95"][0], 0.6 - w, places=4)
        self.assertAlmostEqual(r["interval_95"][1], 0.6 + w, places=4)
        self.assertEqual(r["m_hi"], round(bound.cp_upper(3, 60), 4))

    def test_primary_interval_stays_in_0_1_and_needs_no_plants(self):
        self.assertEqual(bound.primary([0, 0])["interval_95"][0], 0.0)
        self.assertEqual(bound.primary([1, 1])["interval_95"][1], 1.0)
        self.assertNotIn("m_hi", bound.primary([1]))

    def test_secondary_bound_is_given_when_negative(self):
        r = bound.summary([0.2] * 60, 11, 51)
        self.assertLess(r["bound"], 0)

    def test_none_pass(self):
        r = bound.summary([0] * 114, 2, 60)
        self.assertLess(r["bound"], 0)

    def test_sequence_is_below_its_mean_and_monotone_in_passes(self):
        a, b = [1, 0] * 50, [1, 1, 0] * 33 + [1]
        self.assertLess(bound.cs_lower(a), 0.5)
        self.assertLess(bound.cs_lower(a), bound.cs_lower(b))
        self.assertLessEqual(bound.stitched_lower(a), bound.cs_lower(a) + 0.2)


if __name__ == "__main__":
    unittest.main()
