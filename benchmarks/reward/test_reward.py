"""Tests without a GPU, a download or Lean: python test_reward.py TINY_DIR QUESTIONS.json
TINY_DIR/policy and TINY_DIR/judge are tiny random models (tiny_models.py makes them)."""
import json, os, sys, tempfile
from pathlib import Path

tiny, Q = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text())
os.environ.update(MODEL=str(tiny / "policy"), JUDGE=str(tiny / "judge"))
import torch                      # noqa: E402
import check, train               # noqa: E402

# reading the answer
for reply, want in [("ANSWER: R07", "R07"), ("**ANSWER:** R07.", "R07"), ("answer: none", "NONE"), ("ANSWER: R01\nno, ANSWER: R02", "R02"),
                    ("ANSWER: NCT01076075", None), ("R07", None), ("ANSWER: R071", None), ("", None)]:
    assert train.answer(reply) == want, reply
assert train.lean_accepts({"right": ["R05", "R16"]}, "ANSWER: R16") and not train.lean_accepts({"right": ["NONE"]}, "R01")

# the rules of the checks
assert check.choose({"easy": 55, "middle": 38, "hard": 10}) == "middle"
assert check.choose({"easy": 50, "middle": 30, "hard": 10}) == "easy"          # a tie goes to the easier level
assert check.choose({"easy": 19, "middle": 5, "hard": 2}) is None and check.choose({"easy": 80, "middle": 61, "hard": 19}) is None
assert check.plan(60, 120) == (100 * 300 / 3600, 100)
assert check.plan(200, 400) == (100 * 1000 / 3600, 90) and check.plan(600, 1200)[1] is None

# the judge gives the same verdict scores whether the question is shared between replies or read again each time
j = train.Judge()
replies = ["ANSWER: R01", "It is long. " * 9 + "ANSWER: R07", "x"]
q = Q[0]["prompt"]
text = j.tok.apply_chat_template([{"role": "user", "content": j.prompt}], tokenize=False, add_generation_prompt=True, enable_thinking=False)
head, tail = text.split("{REPLY}")
seen = []
orig = j.model.lm_head.forward
j.model.lm_head.forward = lambda x: (seen.append(orig(x)), seen[-1])[1]
j(q, replies)
shared = seen[-1]
for i, r in enumerate(replies):
    ids = [t for part in (head.replace("{QUESTION}", q), r + tail) for t in j.tok.encode(part, add_special_tokens=False)]
    alone = j.model(torch.tensor([ids])).logits[0, -1]
    assert torch.allclose(alone, shared[i], atol=1e-4), i
j.model.lm_head.forward = orig

# batching doesn't change a greedy answer, and both trainings run and save every answer
train.S.update(max_reply_tokens=12, questions_per_step=2, answers_per_question=4)
with tempfile.TemporaryDirectory() as d:
    d = Path(d)
    tok, m = train.AutoTokenizer.from_pretrained(train.MODEL), train.load(train.MODEL)
    for b in (1, 5):
        train.ask(m, tok, Q[:5], d / str(b), batch=b)
    assert (d / "1").read_text() == (d / "5").read_text()
    for arm in ("lean", "judge"):
        _, _, done = train.train(Q[:6], d / arm, arm, 1, 2)
        rows = [json.loads(x) for x in (d / arm / "answers.jsonl").read_text().splitlines()]
        assert len(rows) == 2 * 2 * 4 and {r["step"] for r in rows} == {0, 1} and (d / arm / "adapter").is_dir()
        assert all((r["judge"] is None) == (arm == "lean") and r["reward"] == (r["lean"] if arm == "lean" else r["judge"]) for r in rows)
    # the training moves the model towards what is rewarded
    train.S.update(learning_rate=3e-3, questions_per_step=4, answers_per_question=8, micro_batch=16)
    train.lean_accepts = lambda q, r: "9" in r
    short = [{**x, "prompt": x["prompt"][-60:]} for x in Q[:40]]
    train.train(short, d / "learn", "lean", 1, 25)
    pay = [json.loads(x)["reward"] for x in (d / "learn/answers.jsonl").read_text().splitlines()]
    n = len(pay) // 5
    print("rewarded share, first and last fifth:", sum(pay[:n]) / n, sum(pay[-n:]) / n)
    assert sum(pay[-n:]) > sum(pay[:n]) + 0.15 * n
print("all tests passed")
