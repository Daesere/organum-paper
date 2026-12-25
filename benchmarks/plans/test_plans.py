"""Made-up replies for trials: LOOP_FAKE=test_plans. No model is called. Also checks of the program itself: python3 test_plans.py"""
import os

import plans
import solve


class Client:
    def call(self, model, system, content):
        text = content[0]["text"]
        c = next(c for kind in ("practice", "test") if (p := plans.HERE / f"drawn/{kind}.json").exists() for c in plans.read(p)["challenges"]
                 if plans.english(c) in text and plans.rows(c) in text)
        n, turn, usage = int(c["id"][2:]), text.count("message to you"), {"input_tokens": 5000, "output_tokens": 9000}
        good, bad, proof = plans.write(c["plan"]), plans.write(c["shortcuts"][n % 10]), "```lean\ntheorem claim : Q plan := by decide +kernel\n```"
        if "Lean 4" not in system:
            if n % 10 == 9:
                return "```plan\nUNKNOWN\n```", usage
            if n % 10 == 8:
                return "```plan\nfirst give R01\n```", usage
            easy = os.environ.get("FAKE_EASY") or c["level"] == 1
            return good if easy or n % 5 == 0 else bad, usage
        if n % 5 == 4:                                         # never solved: wrong, unreadable, then a forbidden word
            return [bad + proof, "```plan\nA: R01\n```" + proof, good + proof.replace("decide +kernel", "native_decide")][max(0, (turn + 1) // 2 - 1) % 3], usage
        return (bad if turn < 2 and n % 2 else good) + "\n" + proof, usage


if __name__ == "__main__":
    P = lambda t: plans.parse(f"```plan\n{t}\n```")
    assert P("UNKNOWN")[1] == "unknown" and P("unknown")[1] == "unknown"
    assert P("A: R91 | none: B | rash: C\nB: R92 | none: stop | nausea: stop\nC: R93 | none: stop")[0] == {
        "give": "R91", "next": {"give": "R92", "next": None, "after": {"nausea": None}}, "after": {"rash": {"give": "R93", "next": None, "after": {}}}}
    for t in ("A: R91 | none: A", "A: R91 | none: Z", "A: R91 | rash: stop", "A: R91", "", "give R91", "A: R91 | none: stop\nA: R92 | none: stop", "A: R91 | none: stop | none: stop"):
        assert P(t)[0] is None and P(t)[1], t
    made = [c for i in range(1500) if (c := solve.make(f"check/{i}", 2))]
    for c in made:
        assert plans.parse(plans.write(c["plan"])) == (c["plan"], None)
        F = solve.F
        assert solve.check(c["groups"], c["risk"], c["weeks"], c["plan"])[0] < F(c["target"], 10000)
        assert all(solve.check(c["groups"], c["risk"], c["weeks"], p)[0] >= F(c["target"], 10000) for p in c["shortcuts"])
    print(f"all well, on {len(made)} questions")
