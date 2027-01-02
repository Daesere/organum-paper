# Questions found in real trials and papers (December 28)

A free look before the last training, to see how many different kinds of question real sources ask.
Nothing here has been given to a model.

**Sources.** 60 trials with results, drawn at random from 1,647 that ten searches of ClinicalTrials.gov returned (so not a random sample of all 81,649 trials with results), and 22 papers from eight arXiv categories, November 2025.
Of the papers, only the sentences that name a table and the first tables were read, not the whole text.

**Tables.** 37 of the 60 trials have at least one results table with four or more numbers, 285 such tables together.

**Kinds.** About 30, sorted by Claude; another reader would draw some lines elsewhere.

| From trials | From papers |
|---|---|
| Not worse than the standard, by a set margin | Better than every rival in every column |
| Two products equivalent, within set limits | Which part of a method matters most |
| One group against a fixed target | Does a stated average follow from its values |
| Lowest dose that is close to the best | Do percentages follow from their counts |
| Highest dose under a limit on side effects | Which signals exceed a detection limit |
| A combination better than each of its parts | Do two measurements agree within their errors |
| First time point at which an effect is there | Does the observed order match the predicted one |
| When an effect peaks, and whether it fades | One option both cheaper and better |
| Dose doubled, exposure doubled | A sign that holds in every subset |
| An effect that holds in every subgroup | Growth at the expected rate |
| A target met for every strain at once | Loosest setting with an error under a limit |
| A result that survives the worst case for dropouts | Better than chance, and than people |
| Benefit set against harm | Two surveys that contradict each other |
| Largest excess of a side effect | Best on average but not everywhere |
| Several outcomes tested, with a correction | |
| Difference with its interval | |

**Four written in Lean**, on the sources' own numbers, each with a claim that Lean accepts. A wrong claim was refused for each.

1. `1-eye-injections.lean`: [NCT04429503](https://clinicaltrials.gov/study/NCT04429503)
2. `2-sea-temperature.lean`: [arXiv 2511.05629](https://arxiv.org/abs/2511.05629), Table 2
3. `3-stated-averages.lean`: [arXiv 2511.22050](https://arxiv.org/abs/2511.22050), Tables 1 to 4
4. `4-two-factories.lean`: [NCT02637037](https://clinicaltrials.gov/study/NCT02637037)
