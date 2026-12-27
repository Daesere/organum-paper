# A third exploratory training (written 2026-12-27, before it is run)

Thomas asked for a setup that mixes AlphaProof's way with partial rewards, run in the background. It stays out of the paper unless
Thomas decides otherwise.

## What is taken from where

| From | Idea | Here |
| --- | --- | --- |
| [AlphaProof](https://pmc.ncbi.nlm.nih.gov/articles/PMC12999475/) | only Lean decides the reward; nobody marks challenges beforehand | kept |
| AlphaProof | a matchmaker prefers challenges with mixed results, and leaves those always or never solved | a quarter of the challenges are ones with mixed results |
| AlphaProof | very many challenges, and variants of a hard one | 3,000 practice challenges, most of them variants of recorded pairs with the numbers moved by up to 5 |
| AlphaProof | the budget grows for harder problems | not kept; instead three levels, the next one opened at an average reward of 0.5 |
| AlphaProof | first supervised training on human proofs, then a tree search | not kept |
| Partial rewards | a stronger claim earns more | kept, but steep: ((lo + 1) / hi) to the power 4 |

**Partial rewards, and why they are steep.** A bonus for steps on the way leaves the best answer unchanged if it is paid as a
difference of potentials that ends at zero ([overview](https://arxiv.org/pdf/2402.07411)). Our model answers in one go, so such a
bonus cancels out, and we don't use one. What is left is the reward of the final claim. The exact change earns 1 and is always the best
answer. A claim twice as wide as needed earns 0.06, so a safe answer earns next to nothing.
A small published comparison found plain right-or-wrong rewards slightly better than tiered ones
([one run each, 0.5B model](https://tripathysagar.github.io/sagaTrip/13_grpo-reward-design.html)). Steep partial rewards are close to that.

**Checked beforehand, over every lo and hi:** the best fixed answer earns 0.057 on the test challenges, and 0.068, 0.045 and 0.051 on the
three levels. A rule that uses the table but rounds down instead of up is exact on 56% of the test challenges, so
level 3 needs the last step of the arithmetic too.

**The two faults of the last check are fixed.** The limit is 1,000 tokens instead of 600 (400 for the shortest way of asking), and
Lean gets the last complete theorem of a reply, not the last mention of one.

## What the notebook does by itself (9 hours at most)

1. It tests the memory with one training step.
2. The untrained Qwen3-1.7B gets 4 tries at each of 48 practice challenges, asked in three ways, from the least help to the most:
   work first; the same, with the arithmetic shown in the example; the same, with the first words of that arithmetic already written.
3. **Gate.** The way with the least help whose average reward lies between 0.10 and 0.80 is used. If there is none, it stops.
4. Two trainings, seeds 1 and 2, of up to 200 steps or until the time runs out. Then the tries on the test, and the score.

## What counts as success

200 test challenges with recorded numbers, from trials that aren't in the training, none of them used before; 4 tries each. The average reward of
a try after training is higher than
1. the untrained model's, and
2. the best fixed answer's, picked on the same test challenges,

each in both trainings, with the 95% interval of the mean difference above zero.

**What it would mean.** The gate only lets through a model that already uses the table in some tries, so 2 is nearly met before the training starts, and 1 is
the real test. A success says that Lean's reward made the model work out the right numbers more reliably. If the example showed the arithmetic,
it doesn't say that the model found the method. It would hold for this model and this kind of challenge.

**My estimate before the run:** about even odds of a success. The gate may stop it (perhaps one in four), and with these long replies there is time for
only about 70 to 200 steps.
