"""Unit tests of the number check in read.py: python3 -m unittest test_numbers (from this folder)."""
import unittest

import read


def rec(body):
    return f"namespace Organum\ndef R0123456789abcdef : Nat :=\n  {body}\nend Organum\n"


def problems(body, quote):
    meta = {"records": [{"name": "R0123456789abcdef", "quote": quote}]}
    return read.numbers_unquoted(meta, rec(body))


class Numbers(unittest.TestCase):
    def test_numeral_in_quote(self):
        self.assertEqual(problems("12", "n = 12 animals"), [])
        self.assertTrue(problems("13", "n = 12 animals"))

    def test_word_helper_is_counted(self):
        self.assertEqual(problems("NumberWord.three.toNat", "in three replications"), [])
        self.assertTrue(problems("NumberWord.three.toNat", "in four replications"))
        self.assertTrue(problems("NumberWord.three.toNat", "in 4 replications"))

    def test_bare_word_and_numeral_match_by_value(self):
        self.assertEqual(problems("three", "in 3 replications"), [])
        self.assertEqual(problems("3", "in three replications"), [])
        self.assertTrue(problems("three", "in some replications"))

    def test_word_values(self):
        self.assertEqual(read.record_numbers(rec("NumberWord.three.toNat"))["R0123456789abcdef"], ["3"])
        self.assertEqual(read.record_numbers(rec("(.twelve)"))["R0123456789abcdef"], ["12"])

    def test_comma_separated_whole_numbers(self):
        self.assertEqual(problems("1", "F1,6"), [])
        self.assertEqual(problems("6", "F1,6"), [])
        self.assertTrue(problems("7", "F1,6"))

    def test_bracketed_range(self):
        self.assertEqual(problems("56", "[56,60]"), [])
        self.assertEqual(problems("60", "[56,60]"), [])
        self.assertTrue(problems("58", "[56,60]"))
        self.assertTrue(problems("5660", "[56,60]"))

    def test_arithmetic_counts_by_value(self):
        self.assertEqual(problems("2 * 3", "n = 6"), [])
        self.assertTrue(problems("2 * 3", "2 and 3"))
        self.assertEqual(read.record_numbers(rec("(1.5 + 2)"))["R0123456789abcdef"], ["3.5"])
        self.assertEqual(read.record_numbers(rec("2 + 3 * 4"))["R0123456789abcdef"], ["14"])

    def test_other_helper_is_refused(self):
        self.assertTrue(problems("Foo.size.toNat", "size 12"))
        self.assertTrue(problems("Nat.succ 2", "3"))

    def test_strings_and_comments_are_not_read(self):
        self.assertEqual(read.record_numbers(rec('0 -- three'))["R0123456789abcdef"], ["0"])
        self.assertEqual(read.record_numbers(rec('(7 : Nat) /- ten -/'))["R0123456789abcdef"], ["7"])


class Marks(unittest.TestCase):
    claim = "inducible defenses greatly intensify cannibalism"

    def test_ok(self):
        meta = {"not_stated_words": [{"word": "greatly", "why": "no test"}]}
        self.assertEqual(read.marks_problems(meta, "/-- not stated: greatly: no test -/", self.claim), [])

    def test_word_not_in_claim(self):
        meta = {"not_stated_words": [{"word": "hugely", "why": "x"}]}
        self.assertTrue(read.marks_problems(meta, "not stated: hugely: x", self.claim))

    def test_unlisted_or_missing_line(self):
        self.assertTrue(read.marks_problems({"not_stated_words": []}, "not stated: greatly: x", self.claim))
        self.assertTrue(read.marks_problems({"not_stated_words": [{"word": "greatly"}]}, "-- nothing", self.claim))


if __name__ == "__main__":
    unittest.main()
