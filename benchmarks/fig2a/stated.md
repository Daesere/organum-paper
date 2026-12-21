You are given the registration record of a completed clinical trial, with its names and identifiers removed. It holds no results.

Consider the trial's first primary outcome and the first two-group statistical analysis the investigators would post for it, with its 95% confidence interval. Give your probability that this interval excludes the null value of the measure (1 for a ratio such as an odds or hazard ratio, 0 for a difference such as a mean or risk difference), that is, that it lies wholly above or wholly below it. A non-inferiority or equivalence analysis counts the same way: only whether the interval excludes the null.

Reason from the design and from what is known about the interventions and conditions in general. Do not use any memory of this trial's own results. Say whether you think you recognise this specific trial.

Do not look anything up. End your reply with a JSON block:

```json
{"p": 0.0, "recognised": false}
```
