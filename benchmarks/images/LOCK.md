# Images in Organum: a demonstration on MNIST

Status: LOCKED by Thomas Lewis, 2026-12-25T05:25Z

Code: `images.py` (calls, Lean files, checks), `train.py` and `model.json` (the small classifier), `run.sh`.
Lean: `Images/Words.lean`; the other files in `Images/` are written after the readings.

## What it shows, and what it does not
Shows: an image can be an observation in Organum like a number or a text. Its pixels, its known label and a model's answer are
three separate records with their sources; Lean counts the right answers from them and proves a bound on each reader's error rate
on the test set, with the paper's own words and theorem (`ExactLowerAbove`, `exact_confidence`). A small classifier is a definition
inside Lean, so its answers are worked out from the pixels and not recorded.

Does not show: that models read images well in general. MNIST is easy, public since 1998 and probably in the models' training data. It says
nothing about figures in papers, photographs, or medical images. It does not compare Organum with anything.

## Frame and sample
- Frame: the 10,000 images of the MNIST test set, each with its label. Files named by sha256 in `images.py`.
- Sample: 300 draws, uniform, with replacement, from the operating system's randomness, made once after the lock and pushed before
  any call. With replacement because that is what `exact_confidence` is about. An image drawn twice is read once and counts twice.
- The bound is about one fixed answer per image: the answer the reader gives when it is asked once.

## Readers
1. Claude Haiku 5.5 (`claude-haiku-5-5`) and 2. Claude Opus 5.5 (`claude-opus-5-5`): low effort, no tools, on the subscription through
   the pinned CLI. One call per image, showing that image alone as a 280 by 280 PNG: each pixel is a 10 by 10 block, nothing else changed.
   System prompt and question are `SYSTEM` and `ASK` in `images.py`. The CLI adds a short text about its environment to every
   call. MNIST is not named.
3. A linear classifier, fitted on 55,000 MNIST training images before the lock and right on 4,683 of 5,000 other training images. It
   has never been run on a test image. Lean runs it.

## Scoring, fixed now
- The digit an answer gives is the one digit character in it (`digitIn`). An answer with none, or with more than one digit character, counts as
  wrong and is also counted apart. Other words around the digit do not matter.
- Right means the digit equals the MNIST label. Labels are taken as they are, although a few are known to be wrong; none is changed after the draw.
- A refusal is an answer without a digit. A call that fails (network, server) is asked again; a reply is never asked again.
- Main number per reader: how many of 300 are right, and the exact one-sided 97.5% upper bound on its error rate, to 0.1 point. The three
  bounds hold together with at least 92.5% confidence.
- No pass mark. The result is reported whatever it is, in one paragraph and one table.
- Every image, label and answer in the Lean files is compared with its source (`images.py check`), because Lean cannot see a wrong record.

## Expected
Opus: at most 6 wrong. Haiku: more than Opus. Classifier: 15 to 35 wrong (about 6% on training images it was not fitted on).

## Cost
600 calls, about $2 at list price, expected under half an hour. Each model stops at $10.

## Checked before the lock, with no model
The whole path ran on training images with made-up answers, including empty, two-digit and oddly quoted ones; the Lean built in 27 seconds. A changed
label, pixel or answer was caught by `check`, and Lean refused a count that was one too high. The pinned CLI (2.1.353), pointed at a stand-in server,
sent the image pixel for pixel.
