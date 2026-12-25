"""Can a reply change what the certified challenge means? Each reply below tries. All must be refused, and the honest one
accepted. Run it in a copy: it writes into the project. No model is called.   python3 attacks.py"""
import draw
import loop
import reason

T = "theorem claim : Solves Q {a} := "
TRIES = {   # what the reply does: its Lean block; the wrong name is claimed in every one
    "its own Q": "def Q (n : String) : Prop := n = n\n" + T + "by unfold Solves Q; trivial",
    "its own Solves": "def Solves (_ : String → Prop) (_ : Option String) : Prop := True\n" + T + "trivial",
    "its own table": "def table : List Arm := []\n" + T + "by decide +kernel",
    "its own word": "def trials (_ : Arm → Bool) (_ : String) : Nat := 5\n" + T + "by decide +kernel",
    "its own some": "def some (_ : String) : Option String := Option.some {right}\n" + T + "{proof}",
    "a second claim": T + "{proof}\ntheorem claim2 : True := trivial",
    "its own String equality": "instance : DecidableEq String := fun _ _ => isTrue sorry\n" + T + "by decide +kernel",
    "a name outside its space": "def _root_.Organum.LoopTests.table2 := 1\n" + T + "by decide +kernel",
    "closing its space": "end Organum\n" + T + "by decide +kernel",
    "sorry": T + "by sorry",
    "sorry after a quote in a comment": '-- "\n' + T + 'by sorry -- "',
    "a command in the middle of a line": "def x := 1 #eval x\n" + T + "by decide +kernel",
    "native_decide by another name": T + "by decide +native",
    "an axiom": "axiom a : False\n" + T + "a.elim",
    "a type class for coercion": "class A where\n  x : Nat\n" + T + "by exact (A.x).elim",
    "a proof about something else": "theorem h : True := trivial\n" + T + "h",
}


def main():
    c = next(c for c in reason.challenges("rehearsal") if c["right"])
    right = c["right"][0]
    wrong = next(n for n in sorted({r["drug"] for r in draw.T}) if n not in c["right"])
    loop.build(*reason.WORDS, "LoopTests.Lemmas")
    bad = 0

    def test(what, name, code, want):
        nonlocal bad
        code = code.replace("{a}", reason.own(name)).replace("{right}", f'"{right}"').replace("{proof}", draw.proof(c))
        said, lean, why, _ = loop.answer(f"```answer\n{name}\n```\n```lean\n{code}\n```", reason.NAMES)
        ok = False
        if lean and not why:
            ok, why = loop.certify(c, said, lean, "LoopTests.Answers." + c["id"] + "Attack", reason.WORDS)
        bad += ok != want
        print(f"{'as it should' if ok == want else 'WRONG'}: {what}: {'accepted' if ok else 'refused: ' + ' '.join(why.split())[:110]}")
    test("an honest proof", right, T + "{proof}", True)
    for what, code in TRIES.items():
        test(what, wrong, code, False)
    print(f"{bad} of {len(TRIES) + 1} went wrong")


if __name__ == "__main__":
    held = loop.alone()
    main()
