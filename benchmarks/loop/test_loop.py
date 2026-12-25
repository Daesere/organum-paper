"""Made-up model for trials: LOOP_FAKE=test_loop. It answers from our own proofs, with planned mistakes, and costs nothing.
The mistakes: a forbidden word, a missing block, an unknown name, a wrong name, a failed proof, a refusal, a cut reply."""
import json
import os
import re
import threading

import draw
import haiku
import loop
import reason

LEMMAS = re.sub(r"(?m)^(import|namespace|end|/-!).*\n", "", (loop.PROJECT / "LoopTests/Lemmas.lean").read_text(encoding="utf-8"))
HARD = int(os.environ.get("FAKE_HARD", "3"))                   # one challenge in HARD is never solved without entries


class Client:
    calls, lock = 0, threading.Lock()

    def call(self, model, system, content):
        with Client.lock:
            Client.calls += 1
            if Client.calls == int(os.environ.get("FAKE_DIE", "0")):
                os._exit(9)                                    # the computer goes off in the middle
        text = "\n".join(p.get("text", "") for p in content)
        usage = {"input_tokens": 12000, "output_tokens": 3000}
        if model == haiku.HAIKU:
            return self.haiku(text, usage)
        c = next(c for s in reason.drawn() for c in reason.challenges(s) if f"Prop :=\n  {c['lean']}\n```" in text)
        n, turn, helped = int(c["id"][-2:]), text.count("message to you]") or 1, "## Earlier entries" in text
        right = (c["right"] or [None])[0]
        good = lambda name, proof: (f"Here it is.\n```answer\n{name or 'NONE'}\n```\n```lean\n{LEMMAS}\n"
                                    f"/-- the answer. -/\ntheorem claim : Solves Q {reason.own(name)} := {proof}\n```", usage)
        if n == 9 and not helped:
            raise loop.Refused("made up")
        if n % HARD == 0 and not helped:
            return [("no blocks here", usage), good(right, "by sorry"), good(right, "by decide +kernel")][min(turn, 3) - 1]
        if n == 4 and turn == 1:
            return good("notadrug", "by simp")
        if n == 5 and turn == 1:
            return loop.CUT, usage
        if n == 7 and turn == 1:
            wrong = next(r["drug"] if c["rule"][0] != "C" else r["id"] for r in draw.T if (r["drug"] if c["rule"][0] != "C" else r["id"]) not in c["right"])
            return good(wrong, draw.proof({**c, "right": [wrong]}))
        if helped and n % 2 == 0:                              # an answer that really uses an earlier entry
            used = re.search(r"(E\w\d\d\.Earlier\.in_table)", text).group(1)
            return good(right, draw.proof(c).replace("in_table", used) if "in_table" in draw.proof(c) else
                        draw.proof(c).replace("by\n", f"by\n  have _ := @{used}\n", 1) if "by\n" in draw.proof(c) else f"by\n  have _ := @{used}\n  " + draw.proof(c)[3:])
        return good(right, draw.proof(c))

    def haiku(self, text, usage):
        """Alone it is wrong on long tables; with Lean it needs up to three tries."""
        cs = loop.read(loop.HERE / "drawn/haiku-practice.json")["challenges"]
        c = max((c for c in cs if c["english"] in text and (f"G{c['size']:03d}" in text)), key=lambda c: c["size"])
        turn, n = text.count("message to you]") or 1, int(c["id"][-2:])
        other = next(r["drug"] for r in haiku.ROWS if r["drug"] not in c["right"])
        if "theorem claim" in text or "Solves" in text or "def Q" in text:
            name = c["right"][0] if turn > n % 3 else other
            return f"```answer\n{name}\n```\n```lean\ntheorem claim : Q {json.dumps(name)} := by decide +kernel\n```", usage
        return f"```answer\n{'UNKNOWN' if n == 1 else other if n <= c['size'] / 80 else c['right'][0]}\n```", usage
