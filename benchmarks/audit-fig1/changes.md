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
- *Records are called R1, R2, ...* where a theorem is shown. The full names are with each record's Lean.
- *Keyboard shortcuts, a "come back later" flag, export and import.* The flag is not an answer and the scoring ignores it.

More on the page can make the author's check more thorough than the first version would have. It adds nothing about the judges.

**2026-12-23, later the same day.** A first offline file had been given to the author. No answer from it had been received.

- *Whole-paper machine translations* (`set/full/`) of the four papers that are not in English: items 21 (Uzbek), 32 (Persian),
  35 (Russian) and 41 (Portuguese). Each page has its English beside the original, labelled as a machine translation, and the search
  covers both. The first file said that these texts were not translated. Without them the author could not check a "not stated" there.
- Claude (Opus 5.6) wrote them from the papers, without opening the Lean files or the verdicts while doing so. Earlier the same day it
  had seen the Lean of these items, to write the plain readings and translate the passages. It has not seen a verdict on them.
- Reference lists, author biographies and a journal's contents pages are left out, with a note in their place. The Persian was translated
  from page images, because the extracted text had lost numbers. For the other three, every numeral in the English was checked by code
  against the same page of the original (centuries aside, which the originals write in Roman numerals). Nobody who reads the languages has checked any of the four.
- The passages on the left were translated earlier and separately, so their wording can differ from the full text's.
- Items, order, questions and answer format are unchanged. Answers saved in or exported from the first file load in this one.

**2026-12-24.** Answers may already have been saved on the author's computer. None has been received.

- *One file for both audits.* The page can now hold the Fig. 1b set (`../audit-fig1b`) beside this one, because the author does both on the
  same flight. Each set keeps its own id, items, order, answers and scoring. One export holds both, and `split.py` cuts it in two.
- *The guide* says there are two sets and what each is for (`about.txt`), and asks the author not to open either run, its backup or its report.
- What the 45 items show is unchanged, which was checked by comparing the data in the new file with the data in the file the author had.
  Answers saved in or exported from either earlier file load in it.
- Claude (Opus 5.6) read the Fig. 1 verdicts on 2026-12-23, to sort the failures (`../fig1-failures`). That is why nothing an item
  shows was edited here.
- In the Fig. 1b set only, a record's word is not marked inside a longer word. The Fig. 1 marks stay as they were given out.
