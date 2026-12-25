# Training reward test (design approved, NOT locked, nothing run)

Does Lean's check work as a training reward? A small open model is trained with GRPO on questions about trial records,
once with Lean deciding which answers are rewarded and once with an AI judge, and both are compared with the untrained
model on new questions. Design with one complete example: https://claude.ai/artifact/C2nSqmoEPpkQL4wZPfiA2a

| File | What it does |
| --- | --- |
| `questions.py` | draws questions from `../fig2b/arms-v2.jsonl`; Lean proves the verdict of every possible answer |
| `train.py` | one training (`lean` or `judge`), or one round of answers |
| `check.py` | the two checks before the lock: is the untrained model wrong often enough, and how long does a step take |
| `real.py` | the real run; refuses to start if a file differs from `lock.json` |
| `score.py` | scores the real run once |
| `make_notebook.py` | packs code and questions into one Kaggle notebook |
| `test_reward.py`, `tiny_models.py` | tests on a CPU with tiny random models |

```
python questions.py draw test easy 100 throwaway-check checks/check-easy && python questions.py prove checks/check-easy
python make_notebook.py check checks check.ipynb
python tiny_models.py checks/check-easy.json TINY && python test_reward.py TINY checks/check-easy.json
```

`checks/` holds the throwaway questions: 100 per level for the first check (trials of the test half) and 160 per level for
the timing (trials of the training half). They are never used again.

On these questions Lean's reward equals what an answer key would give. What it shows is that a stated requirement is
enough to train on, not that Lean beats an answer key.
