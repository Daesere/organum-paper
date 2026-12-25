"""Tests of the training on a CPU: python test_train.py TINY_MODEL_DIR (tiny_models.py makes it; needs Lean, no download)."""
import json, os, sys, tempfile
from pathlib import Path

os.environ["MODEL"] = sys.argv[1]
import check, score, train                        # noqa: E402
from challenges import draw                       # noqa: E402
from solve import proof                           # noqa: E402

# the rules of the check
r = lambda settled, pay: {"challenges": 100, "settled in 8 tries": settled, "average reward of a try": pay}
assert check.choose({"plain": r(10, .1), "examples": r(90, .5)}) == "plain"
assert check.choose({"plain": r(9, .1), "examples": r(10, .5)}) == "examples"
assert check.choose({"plain": r(9, .1), "examples": r(9, .1)}) is None and check.choose({"plain": r(100, .8), "examples": r(9, .1)}) is None
assert check.plan(100, 10)[1] == 100 and check.plan(1e4, 10)[1] is None and 50 <= check.plan(600, 10)[1] < 100

# the comparison
a, b = [[.5, .4] * 150] * 3, [.3, .4] * 150
assert score.compare(a, b)["better"] and not score.compare([b] * 3, b)["better"] and not score.compare([a[0], a[0], [.0] * 300], b)["better"]

C = draw("train", 12, "tests")
assert [g is not None for g, _ in train.settle(C, [proof(c) for c in C])] == [True] * 12
train.S.update(max_proof_tokens=12, challenges_per_step=2, tries=4)
with tempfile.TemporaryDirectory() as d:
    d = Path(d)
    done = train.train(C, d / "run", "examples", 1, 2)
    rows = [json.loads(x) for x in (d / "run/tries.jsonl").read_text().splitlines()]
    assert len(rows) == 16 and {x["step"] for x in rows} == {0, 1} and done["steps"] == 2
    tok, m = train.load()
    from peft import PeftModel
    train.tries(PeftModel.from_pretrained(m, d / "run/adapter"), tok, C[:3], d / "t.jsonl", "plain")
    assert [json.loads(x)["id"] for x in (d / "t.jsonl").read_text().splitlines()] == [c["id"] for c in C[:3] for _ in range(4)]
    # the training moves the model towards what is rewarded, also when the reward is graded
    train.S.update(learning_rate=3e-3, challenges_per_step=4, tries=8, micro_batch=16)
    train.settle = lambda C, R: [(None, min(1.0, x.count("0") / 4)) for x in R]
    train.prompt = lambda tok, c, style: c["lean"][-60:]
    train.train(draw("train", 60, "tests"), d / "learn", "plain", 1, 25)
    pay = [json.loads(x)["reward"] for x in (d / "learn/tries.jsonl").read_text().splitlines()]
    n = len(pay) // 5
    print("average reward, first and last fifth:", sum(pay[:n]) / n, sum(pay[-n:]) / n)
    assert sum(pay[-n:]) > sum(pay[:n]) + 0.15 * n
print("all tests passed")
