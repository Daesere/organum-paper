# Changes since the protocol

`protocol.md` is unchanged. What changed in how the audit is given, and why.

**2026-12-23, before any answer was given (the hosted page held none).** The author will do the audit on a flight, without internet.

- The page is now one offline file, built by `offline.py`. The 45 claims, their order, the questions, the answers, the reasons, the
  standard and the analysis are the same.
- *Full papers inside.* The protocol links the paper. The file holds the text the reader and the judges had, checked against the
  hash in the Lean file, and the PDF. The two papers read from LaTeX come with the PDF from arXiv.
- *Marked passages and values.* The passages were already shown. They are now also marked in the text, and each value of a record
  that a search finds in the paper links to the place. Done by code with the reader's own matching rule.
- *Plain reading of each part of a theorem* (`parts.py`; by hand in `set/parts.json` where no rule applies). Machine-written from the
  Lean alone, without the verdicts. It makes no comparison with the claim. The Lean decides if they differ.
- *Machine translations* of the quoted passages that are not in English, labelled as such, beside the original.
  Four papers are not in English (items 21, 32, 35 and 41); their full texts are not translated, and the page says so.
- *Records are called R1, R2, ...* where a theorem is shown. The full names are with each record's Lean.
- *Keyboard shortcuts, a "come back later" flag, export and import.* The flag is not an answer and the scoring ignores it.

More on the page can make the author's check more thorough than the first version would have. It adds nothing about the judges.
