"""Made-up model for trials: LOOP_FAKE=test_loop. It answers from our own proofs, with planned mistakes, and costs nothing.
The mistakes: a forbidden word, a missing block, an unknown name, a wrong name, a failed proof, a refusal, a cut reply."""
import json
import os
import re
import threading

import draw
import haiku
import kinds
import loop
import reason
import run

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
            if "everyRow" in text or "medicine" in text.split("## The records")[0]:
                return self.haiku(text, usage)
            if "## The words" not in text:                     # a harder challenge without Lean: often wrong
                c = next(c for s in reason.drawn() for c in reason.challenges(s) if c["english"] in text)
                return f"```answer\n{(c['right'] or ['NONE'])[0] if ord(c['id'][1]) % 2 else 'A001'}\n```", usage
        if "format that is asked for" in system:
            return self.reader(content, text, {"input_tokens": 9000, "output_tokens": 800})
        if "about recorded data, and" in system:
            c = next(c for cs in kinds.challenges().values() for c in cs if c["english"] in text)
            if c["id"].endswith("4") or c["id"].startswith(os.environ.get("FAKE_FAIL", "-")):
                return "```answer\nx\n```", usage
            turn = text.count("message to you]") or 1
            name = c["right"][0]
            return f"```answer\n{name}\n```\n```lean\ntheorem claim : Solves Q (some {json.dumps(name)}) := by\n  show Q {json.dumps(name)}\n  {'rfl' if turn == 1 else 'unfold Q; decide +kernel'}\n```", usage
        if "one lemma about" in system:
            says = re.search(r"theorem claim : (.*)\n", text).group(1)
            return f"```lean\ntheorem claim : {says} := by {'decide +kernel' if 'records1' in says else 'simp [ev, pa, good]'}\n```", usage
        if "in a system that checks every step" in system:
            return self.run(text, usage)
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
        cs = [c for f in loop.HERE.glob("drawn/haiku-*.json") for c in loop.read(f)["challenges"]]
        c = max((c for c in cs if c["english"] in text and (f"G{c['size']:03d}" in text)), key=lambda c: c["size"])
        turn, n = text.count("message to you]") or 1, int(c["id"][-2:])
        other = next(r["drug"] for r in haiku.ROWS if r["drug"] not in c["right"])
        if "theorem claim" in text or "Solves" in text or "def Q" in text:
            name = c["right"][0] if turn > n % 3 else other
            return f"```answer\n{name}\n```\n```lean\ntheorem claim : Q {json.dumps(name)} := by decide +kernel\n```", usage
        return f"```answer\n{'UNKNOWN' if n == 1 else other if n <= (20 if os.environ.get('TRIAL') == 'pass' else c['size'] / 80) else c['right'][0]}\n```", usage

    def run(self, text, usage):
        """The full run: asks for records, answers with a wrong name once, then rightly."""
        n = max(int(x) for x in re.findall(r"def records(\d)", text))
        held = [r for i in range(1, n + 1) for r in run.phase(i)]
        options, turn = loop.read(run.CASE)["options"], text.count("message to you]") or 1
        right = run.answer(held, options)
        if right is None:
            return "```needs\n" + "\n".join(f"{d}: too few trials" for d in options if run.totals(held, d)[0] < 2) + "\n```", usage
        name = right if turn > 1 or os.environ.get("FAKE_EASY") else next(d for d in options if d != right)
        have = "have _ := @ev_append\n  " if turn != 2 else ""
        return f"```answer\n{name}\n```\n```lean\ntheorem claim : Q {json.dumps(name)} := by\n  {have}unfold Q; decide +kernel\n```", usage

    def reader(self, content, text, usage):
        """Reads the label back, with a wrong value now and then, an unknown, and a reply out of format."""
        d = kinds.drawn() if (loop.HERE / "drawn/kinds-test.json").exists() else kinds.drawn("practice")
        data = [p.get("source", p.get("input_audio", {})).get("data") for p in content if p["type"] != "text"]
        if data:
            kind = "pictures" if "microscope" in text else "clips"
            base = f"{kinds.BCCD}JPEGImages/{{}}.jpg" if kind == "pictures" else f"{kinds.ESC}audio/{{}}"
            r = next(r for r in d[kind] if kinds.base64.b64encode((kinds.DATA / base.format(r["id"])).read_bytes()).decode() == data[0])
        else:
            r = next(r for k in ("findings", "tables") for r in d[k] if f"happened to {r['outcome']} with {r['treatment']} compared with {r['comparison']}?" in text)
        n = 0 if os.environ.get("TRIAL") == "pass" else sum(map(ord, r["id"])) % 12
        if n == 1 and "didn't follow" not in text:
            return "I think it is hard to say.", usage
        if "platelets" in r:
            return f"platelets {'unknown' if n == 2 else r['platelets'] + (n == 3)}, white cells {r['white']}", usage
        if "sound" in r:
            return ("unknown" if n == 2 else "wind" if n == 3 else r["sound"]), usage
        return ("unknown" if n == 2 else "increased" if n == 3 else r["said"]) + '\n"a quote"', usage
