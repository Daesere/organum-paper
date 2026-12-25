"""How a reply is read and counted: one scripted conversation for each rule, on the first practice question for Haiku.
Run it in a copy: it writes into the project. No model is called.   python3 rules.py"""
import json
import sys

import haiku
import loop

C = loop.read(loop.HERE / "drawn/haiku-practice.json")["challenges"][0]
RIGHT, NAMES = C["right"][0], sorted({r["drug"] for r in haiku.ROWS})
WRONG = next(n for n in NAMES if n != RIGHT)
PROOF = "```lean\ntheorem claim : Q x := by decide +kernel\n```"


def says(name, proof=PROOF):
    return f"```answer\n{name}\n```\n{proof}"


BAD, REFUSED = says(WRONG), object()
RULES = [   # the rule, the replies, how it must end, tries used
    ("a right name with its proof is accepted", [says(RIGHT)], "accepted", 1),
    ("capitals, spaces around it and quote marks do not matter", [says(f'  "{RIGHT.upper()}" ')], "accepted", 1),
    ("a wrong name is never accepted, and uses a try", [BAD, says(RIGHT)], "accepted", 2),
    ("a nearly right name is not guessed; it is told once, free", [says(RIGHT[:-1]), says(RIGHT)], "accepted", 1),
    ("the second unknown name uses a try", [says("nothing"), says("nothing"), says(RIGHT)], "accepted", 2),
    ("a reply without a proof uses a try", [says(RIGHT, ""), says(RIGHT)], "accepted", 2),
    ("a reply cut off in the middle uses a try", [says(RIGHT, PROOF[:-4]), says(RIGHT)], "accepted", 2),
    ("only the last answer in a reply counts", [f"```answer\n{WRONG}\n```\n" + says(RIGHT)], "accepted", 1),
    ("the name in the answer decides, not the one in the proof", [says(RIGHT, PROOF.replace("Q x", f'Q "{WRONG}"'))], "accepted", 1),
    ("three tries, then it ends unsolved", [BAD, BAD, BAD], "tries", 3),
    ("UNKNOWN ends it as no answer, not as a wrong one", [BAD, says("UNKNOWN", "")], "gave up", 2),
    ("a refusal by the model ends it unsolved", [REFUSED], "refused", 0),
]


class Script:
    def __init__(self, replies):
        self.replies = list(replies)

    def call(self, model, system, content):
        r = self.replies.pop(0)
        if r is REFUSED:
            raise loop.Refused("no")
        return r, {"input_tokens": 1, "output_tokens": 1}


def main():
    loop.build("LoopTests.HaikuPractice", "LoopTests.Rules")
    print("as it should: unknown values, zero, ties, rounding and NONE (LoopTests/Rules.lean compiles)")
    bad = 0
    for i, (rule, replies, end, tries) in enumerate(RULES):
        (loop.RESULTS / f"rules/{i}.json").unlink(missing_ok=True)
        who = Script(replies)
        s = loop.attempt(who, f"rules/{i}", haiku.HAIKU, "", "", C, NAMES, ["LoopTests.All", "LoopTests.HaikuPractice"], f"LoopTests.Answers.{C['id']}Rule", 3, statement="{q} {n}")
        got = "accepted" if s["accepted"] else s["stopped"].split(":")[0]
        ok = (got, sum(not r["free"] for r in s["replies"]), who.replies) == (end, tries, [])
        ok = ok and (not s["accepted"] or json.dumps(s["answer"]) == json.dumps(RIGHT))
        bad += not ok
        print(f"{'as it should' if ok else 'WRONG: ' + got}: {rule}")
    sys.exit(f"{bad} went wrong" if bad else 0)


if __name__ == "__main__":
    held = loop.alone()
    main()
