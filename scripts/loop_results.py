"""Puts the results of the loop tests into the paper.

    python3 scripts/loop_results.py CHECKOUT            # CHECKOUT: the finished tests, with `lake build` run in benchmarks/loop/project
    python3 scripts/loop_results.py --waiting DATE yes|no   # nothing opened by DATE; yes: the record check is finished

The sentences below were written before any result was opened, one version for each way a result can come out. The script
copies the results' Lean into Results/Loop.lean, where Lean counts every number again with the definitions of
PaperClaims.lean, replaces the sentences that say "pending", and lists the new numbers in numbers.txt. It changes nothing
if one sentence is not found exactly once. Build and check as usual afterwards; then this file can go.
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KINDS = {"planets": "planet table", "text": "paper text", "blood": "images", "sounds": "sound"}
STEPS = {"certified before reasoning": "the challenge was certified before the reasoning started", "first records not enough": "the first records were not enough",
         "fetched all the rule allows": "the program fetched everything that the rule allows", "answer proved": "an answer was proved",
         "earlier entry reused": "the proof used an earlier entry", "released": "the answer was released", "later result taken in": "the later result was taken in"}


def lean(cwd, text):
    p = subprocess.run(["lake", "env", "lean", "--stdin"], cwd=cwd, input=text, capture_output=True, text=True)
    if p.returncode:
        sys.exit(p.stdout + p.stderr)
    return [json.loads(x) for x in p.stdout.splitlines() if x.strip()]


# --- the results, counted by Lean -------------------------------------------------------------------------------------

def counts():
    """name, what it counts, the Lean expression."""
    out = [("loop_records", "trial records that the author checked", "checkedRecords.length"),
           ("loop_records_match", "of those, match their source in every field", "checkedRecords.countP (fun c => !c.wrong && !c.unclear)"),
           ("loop_records_wrong", "differ in at least one", "checkedRecords.countP (·.wrong)"),
           ("loop_records_unclear", "could not be settled", "checkedRecords.countP (·.unclear)"),
           ("loop_challenges", "challenges", "pairs.length"),
           ("loop_right", "THE MAIN NUMBER: a proved answer that is right to its sources, with the earlier entries", "endToEnd pairs"),
           ("loop_strict", "right, and no wrong or unclear record behind the answer", "endToEndStrict pairs"),
           ("loop_refuted", "proved, but false on the sources", "pairs.countP (·.withE.refuted)"),
           ("loop_unsettled", "proved, but resting on a value nobody could read", "pairs.countP (·.withE.unsettled)"),
           ("loop_unsolved", "no proved answer", "pairs.countP (fun p => !p.withE.accepted)"),
           ("loop_with", "solved with the earlier entries", "pairs.countP (·.withE.accepted)"),
           ("loop_alone", "solved without them", "pairs.countP (·.without.accepted)")]
    for k, kind in KINDS.items():
        out.append((f"loop_{k}_right", f"{kind}: answers of 4 that are right to their source", f'{k}Attempts.countP (·.right)'))
        if k != "planets":
            out += [(f"loop_{k}_items", f"{kind}: values entered", f'{k}Items.length'),
                    (f"loop_{k}_match", f"{kind}: what the source shows", f'{k}Items.countP (fun i => i.entered == some i.truth)'),
                    (f"loop_{k}_unknown", f"{kind}: entered as unknown", f'{k}Items.countP (fun i => i.entered == none)')]
    return out + [("loop_tables_items", "facts in tables of papers", "tablesInPapers.length"),
                  ("loop_tables_match", "of those, what the table shows", "tablesInPapers.countP (fun i => i.entered == some i.truth)")]


CLAIMS = [("loop_ai_solves", "the AI proved an answer without earlier entries", "AISolves pairs"),
          ("loop_some_right", "some answer is right to its sources", "SomeAnswerRight pairs"),
          ("loop_entries_help", "earlier entries help by more than chance", "EntriesHelp pairs"),
          ("loop_kinds_answer", "every kind of data led to a right answer, with a simple reader", "EachKindAnswers kinds"),
          ("loop_methods_simple", "every method is simple", "∀ m ∈ methods, Simple m"),
          ("loop_tool_carries", "the tool carried every entry", "ToolCarriesTests tool")]


def copy_results(tests):
    """Writes Results/Loop.lean and returns the numbers and which claims hold."""
    at = tests / "benchmarks/loop/project/LoopTests/Results"
    if (tests / "PaperClaims.lean").read_bytes() != (ROOT / "PaperClaims.lean").read_bytes():
        sys.exit("PaperClaims.lean differs from the one the tests were locked with")
    commit = subprocess.run(["git", "rev-parse", "HEAD"], cwd=tests, capture_output=True, text=True).stdout.strip() or "unknown"

    def take(file, name):
        m = re.search(rf"/-- [^\n]* -/\ndef {name} .*?(?=\n\n)", (at / file).read_text(encoding="utf-8"), re.S)
        return m[0] if m else sys.exit(f"{file} has no {name}")

    head = ("import PaperClaims\n\n/-!\n# Results.Loop\n\nThe results of the loop tests, copied by scripts/loop_results.py from benchmarks/loop/project/LoopTests/Results\n"
            f"at commit {commit}. The proof behind every attempt is there. Lean counts them here again.\n-/\n\n"
            "namespace Organum.Results\nopen PaperClaims\n\n"
            + "\n\n".join(take(f, n) for f, n in (("Reasoning.lean", "checkedRecords"), ("Reasoning.lean", "pairs"), ("Kinds.lean", "kinds"), ("Kinds.lean", "itemsOf"),
                                                   ("Kinds.lean", "tablesInPapers"), ("Main.lean", "methods"), ("Main.lean", "tool")))
            + "\n\n/-- the attempts on one kind. -/\ndef attemptsOf (k : String) : List Attempt := (kinds.filter (·.kind == k)).flatMap (·.attempts)\n"
            + "".join(f'def {k}Items := itemsOf "{kind}"\ndef {k}Attempts := attemptsOf "{kind}"\n' for k, kind in KINDS.items()))
    show = lambda key, e: f'#eval IO.println s!"[\\"{key}\\", {{{e}}}]"\n'
    got = dict(lean(ROOT, head + "".join(show(n, e) for n, _, e in counts()) + "".join(show(n, f"decide ({e})") for n, _, e in CLAIMS)
                    + '#eval for m in methods ++ kinds.map KindResult.method do IO.println s!"[\\"method {m.name}\\", [{m.models.length}, {m.trained}, {m.words}, {m.tries}, {m.limit.getD 0}, {m.code}, {m.rounds}, {decide (Simple m)}]]"\n'))
    body = "".join(f"\n/-- {about}. -/\ntheorem {n} : {e} = {got[n]} := by decide +kernel\n" for n, about, e in counts())
    body += "".join(f"\n/-- {about}{'' if got[n] else ': NO'}. -/\ntheorem {n}{'' if got[n] else '_fails'} : {'' if got[n] else '¬ '}({e}) := by decide +kernel\n" for n, about, e in CLAIMS)
    # the full run stays in the tests' own project, since its requirement is stated there
    run = lean(tests / "benchmarks/loop/project", "import LoopTests.Results.FullRun\nimport LoopTests.Results.Main\nopen Organum Organum.PaperClaims\n"
               '#eval for h in handoffs LoopTests.Run.run do IO.println s!"[\\"{h.1}\\", {h.2}]"\n#eval IO.println s!"[\\"by hand\\", {LoopTests.Run.run.handHelp.length}]"\n')
    names = " ".join((at / f).read_text(encoding="utf-8") for f in ("FullRun.lean", "Main.lean"))
    told = {n: bool(re.search(rf"theorem {n} :", names)) for n in ("completes", "corrected", "in_practice")}
    slips = [json.loads(x) for x in (tests / "benchmarks/loop/results/records/judged.jsonl").read_text(encoding="utf-8").splitlines()]
    last = {x["key"]: x["value"] for x in slips}
    return head + body + "\nend Organum.Results\n", got, {**told, "steps": run[:-1], "by_hand": run[-1][1], "differ": len(last), "ours": sum(v == "our record" for v in last.values())}


# --- the sentences ----------------------------------------------------------------------------------------------------

def texts(n, run):
    """file, the text it has now, the text with the results. {name} is a number of Results/Loop.lean."""
    ok, all_kinds = run["in_practice"], sum(n[f"loop_{k}_right"] > 0 for k in KINDS)
    worked = [s for s, good in run["steps"] if good]
    failed = [STEPS[s] for s, good in run["steps"] if not good]
    mark = lambda name: rf"\lm{{C}}{{{(name if n[name] else name + '_fails').replace('_', chr(92) + '_')}}}"
    c = lambda name: rf"{{{name}}} \lm{{C}}{{{name.replace('_', chr(92) + '_')}}}"
    if run["completes"]:
        short, long = "closed without repair by hand", "All seven steps worked, with no repair by hand."
    elif failed:
        short = f"did not close: {len(worked)} of its 7 steps worked"
        long = f"It did not close. {len(worked)} of the seven steps worked. It is not true that " + ", or that ".join(failed) + "."
    else:
        short, long = "went through all steps, but with repair by hand", "All seven steps worked, but only with repair by hand, so it does not count as closed."
    if "the later result was taken in" in failed:
        overturned = "So it shows nothing about a correction."
    elif run["corrected"]:
        overturned = r"The later result overturned the answer, so a correction was needed, as the case was chosen for \lm{D}{CorrectionExercised}."
    else:
        overturned = r"The later result did not overturn the answer, so no correction was needed \lm{D}{CorrectionExercised}."
    met = lambda yes: r"\textbf{Met.}" if yes else r"\textbf{Not met.}"
    bullets = [n["loop_some_right"] and n["loop_ai_solves"], n["loop_kinds_answer"], run["completes"], n["loop_methods_simple"] and n["loop_tool_carries"]]
    missing = [t for t, yes in zip(("an answer that is right to its sources, and one that the AI proves without earlier entries", "a right answer on every kind of data", "a full run that closes by itself",
                                    "simple methods, with Organum's tool carrying every entry"), bullets) if not yes]
    missing = missing or ["a condition that Lean checks and this list does not name"]      # never expected: stops below
    if ok != all(bullets):
        sys.exit("the list of conditions and in_practice disagree: read LoopTests/Results/Main.lean")
    kinds = rf"{c('loop_planets_right')} of 4 on the planets, {c('loop_text_right')} of 4 on the text, {c('loop_blood_right')} of 4 on the blood images and {c('loop_sounds_right')} of 4 on the sounds"
    row = lambda label, name: (lambda m: f"{label} & {m[0]} & {'yes' if m[1] else 'no'} & {m[2]:,} & {m[3]} & \\${m[4] / 100:g} & {m[5]:,} & {m[6]} & {'yes' if m[7] else 'no'} \\\\\n")(n[f"method {name}"])
    many = n["loop_alone"] >= 25

    abstract = r"An AI was given 30 certified challenges on trial data, and {loop_right} of them ended in a proved answer that still holds once every record says what its source says. "
    abstract += "Each of four other kinds of data led to at least one such answer. " if all_kinds == 4 else f"Of four other kinds of data, {all_kinds} led to at least one such answer. "
    abstract += f"One full run around the loop {short}. "
    abstract += "These tests are small and all answers come from one model, so they show that the loop can be carried out, and not how often." if ok else "So today we show parts of a solution and not the whole."

    today = "\\textbf{What we can say today.} Part 1 is proved, for the design. "
    if ok:
        today += ("Every condition above is met. So for the tasks we tested we can say: here is one solution that works, and it is made of simple methods. Its scores are in Table~\\ref{tab:four}. "
                  "We cannot say how well it works in other fields or with other models, and we have not tested it with people or organisations.")
    else:
        today += ("The list above is not fully met. What is still missing is " + "; and ".join(missing) + ". So for Part 2 we have parts of a solution. A simple program reads a registry with errors that can be found and corrected, "
                  "and images can be records \\chip{1}. Of 30 certified challenges, {loop_right} ended in an answer that is right to its sources \\chip{2}. After a correction, the decisions that name it can be listed and settled \\chip{3}.")

    T, S = "paper/sections/tests.tex", "paper/sections/appendix-setup.tex"
    return [
        ("paper/main.tex", r"Draft v4.8. Results marked \emph{pending} have not been opened or not been run.", "Draft v4.9."),
        ("paper/sections/abstract.tex", "An AI has tried 30 certified challenges and one full run around the loop, and those results stay closed until a person has checked the records. So today we show parts of a solution and not the whole.", abstract),
        ("paper/sections/claim.tex", "Several results are still closed, so today we show parts of a solution.",
         r"The conditions that we had set beforehand for calling it a solution are all met (Section~\ref{sec:exists})." if ok else
         r"Not every condition that we had set beforehand for calling it a solution is met, so today we show parts of one (Section~\ref{sec:exists})."),
        ("paper/sections/loop.tex", r"\lm{D}{RecordsMatch}, partly pending", r"\lm{D}{RecordsMatch}"),
        ("paper/sections/loop.tex", r"\textcolor{ch2}{\textbf{to be measured}} \chip{2} \lm{D}{AISolves}, pending", r"\textcolor{ch2}{\textbf{measured}} \chip{2} \lm{D}{AISolves}"),
        ("paper/sections/loop.tex", r"\textbf{to be measured} by one full run \lm{D}{LoopCompletes}, pending", r"\textbf{measured} by one full run \lm{D}{LoopCompletes}"),
        (T, "the pending ones were planned with them", "those of the loop were planned with them"),
        (T, r"text, blood images and sound: \emph{pending}", r"facts in text: {loop_text_match} of {loop_text_items}; blood images: {loop_blood_match} of {loop_blood_items} values, two an image; sounds: {loop_sounds_match} of {loop_sounds_items}"),
        (T, r"\emph{pending}: 30 challenges, and 16 on other kinds of data (one rule for these was changed after the lock)",
         rf"challenges on trials: {c('loop_right')} of {{loop_challenges}}; planets: {{loop_planets_right}} of 4; facts in text: {{loop_text_right}} of 4; blood images: {{loop_blood_right}} of 4; sounds: {{loop_sounds_right}} of 4 (one rule for the last four was changed after the lock)"),
        (T, r"\chip{3} & \emph{pending} \\", rf"\chip{{3}} & {short} \\"),
        (T, r"""\textbf{What ``pending'' means.} On 25 December 2026 the author certified and locked the tests of the loop, and the models did their part. We have not opened any of their results. The author first compares every record behind the 30 challenges with its source, without seeing our values or the models' answers. The 16 challenges on other kinds of data are asked after that.""",
         r"""\textbf{How the results were opened.} On 25 December 2026 the author certified and locked the tests of the loop, and the models did their part. No result was opened before the author had compared every record behind the 30 challenges with its source, without seeing our values or the models' answers. The 16 challenges on other kinds of data were asked after that. We had written the sentences that report these results beforehand, one version for each way they could come out."""),
        (T, r"""\textbf{Pending.} Three more kinds of data, labelled by people before this project, have been read by one model each: 102 facts in the text of trial papers, 100 microscope images of blood, and 100 short sounds. The author's check of the trial records behind the next challenge covers 135 records in 1,007 boxes, and will also show how often a person filling in boxes makes a mistake.""",
         rf"""\textbf{{Three more kinds of data.}} People had labelled these before this project, and one model read each. What it entered is what the source shows for {c('loop_text_match')} of {{loop_text_items}} facts in the text of trial papers, {c('loop_blood_match')} of {{loop_blood_items}} values in 100 microscope images of blood, and {c('loop_sounds_match')} of {{loop_sounds_items}} short sounds. It left {{loop_text_unknown}}, {{loop_blood_unknown}} and {{loop_sounds_unknown}} of them unknown.

\textbf{{A person's check of the trial records.}} The author compared the {{loop_records}} records behind the next challenge with their source, in 1,007 boxes. {c('loop_records_match')} records match it in every field, {c('loop_records_wrong')} are wrong in at least one, and {c('loop_records_unclear')} could not be settled. """
         + ("The author's values and ours never differed." if not run["differ"] else f"The author's values and ours differed in {run['differ']} fields. In {run['ours']} of these the source agreed with our record, so a person filling in boxes makes mistakes too." if run["ours"] else f"The author's values and ours differed in {run['differ']} fields, and in none of these did the source agree with our record.")),
        (T, r"\textbf{Pending: 30 challenges.}", r"\textbf{30 challenges on trials.}"),
        (T, r"counted with the entries \lm{D}{endToEnd}.",
         rf"""counted with the entries \lm{{D}}{{endToEnd}}.

\textbf{{The result.}} Of the 30 challenges, {c('loop_right')} ended in an answer that is right to its sources. Of the others, {c('loop_refuted')} ended in an answer that is false once the records are corrected, {c('loop_unsettled')} rest on a value that nobody could read, and {c('loop_unsolved')} were not solved. Without the earlier entries the AI proved an answer to {c('loop_alone')} of the 30."""),
        (T, r"\textbf{Pending: four other kinds of data.} The same model gets four challenges", r"\textbf{Four other kinds of data.} The same model got four challenges"),
        (T, r"which can decide whether every kind gets an answer (Appendix~\ref{app:setup}).", rf"which can decide whether every kind gets an answer (Appendix~\ref{{app:setup}}). Right to their source are {kinds}."),
        (T, r"\textbf{What we know so far.} In a rehearsal,", r"\textbf{Before these tests.} In a rehearsal,"),
        (T, r"\textbf{Pending.} We will report which steps worked. The case is arranged", rf"\textbf{{The result.}} {long} {overturned} The proofs are in \texttt{{FullRun.lean}}, with the tests.\par The case is arranged"),
        (T, "without earlier entries;\n", f"without earlier entries. {met(bullets[0])}\n"),
        (T, "(a rule changed after the lock can decide this);\n", f"(a rule changed after the lock can decide this). {met(bullets[1])}\n"),
        (T, "closed without repair by hand;\n", f"closed without repair by hand. {met(bullets[2])}\n"),
        (T, "Organum's tool carried the entries.\n", f"Organum's tool carried the entries. {met(bullets[3])}\n"),
        (T, "If something on it does not happen, we will say which part is still missing. ", ""),
        (T, "so we will report that beside it", r"so we report that beside it, in Section~\ref{sec:fullrun}"),
        (T, re.compile(r"\\textbf\{What we can say today\.\}[^\n]*"), today),
        ("paper/sections/uses.tex", "The 30 pending challenges use requirements", r"The 30 challenges of Section~\ref{sec:answers} use requirements"),
        ("paper/sections/limits.tex", r"\textbf{The central results are pending.} Until they are opened, no test shows an AI proving answers that are right to their sources, or the loop closing.",
         r"\textbf{Small tests of the loop.} All answers come from one model, and the loop was run once. This gives no rate for the loop." if ok else
         r"\textbf{The practical part is not complete.} Not every condition that we set beforehand is met (Section~\ref{sec:exists}), and the tests are small: one model, and one run of the loop."),
        ("paper/sections/appendix-registered.tex", r"before those of Section~\ref{sec:tests} that are pending", r"before the tests of the loop in Section~\ref{sec:tests}"),
        (S, " The models have done their part of all of them, except for the 16 challenges on the four other kinds of data.", ""),
        (S, r"\textbf{What is reported beside the main number.} We count records that do not match their source, challenges solved with and without earlier entries \lm{D}{Levels3}, and answers that are right with no wrong record behind them \lm{D}{endToEndStrict}. Whether entries help by more than chance is a statement of its own \lm{D}{EntriesHelp}.",
         rf"\textbf{{Beside the main number.}} The AI solved {c('loop_with')} challenges with the earlier entries and {{loop_alone}} without them \lm{{D}}{{Levels3}}. Of the answers that are right, {c('loop_strict')} have no wrong or unclear record behind them \lm{{D}}{{endToEndStrict}}. Of the facts stated in tables of papers, {{loop_tables_match}} of {{loop_tables_items}} were entered as the table shows them."),
        (S, "For the pending tests we count", "The tries of the solver and the writer are the most that their program allows; each of the 30 challenges got one. For the tests of the loop we count"),
        (S, "Reader of papers & \\textbf{2}", row("Solver of the challenges", "reasoner") + row("Writer of entries", "entry writer") + row("Solver in the full run", "solver in the full run") + "Reader of papers & \\textbf{2}"),
        (S, r"The two attempts at each challenge measure this, but if Opus solves 25 or more without them, no help can show \lm{P}{no\_help\_can\_show}, and the rehearsal points that way.",
         rf"The two attempts at each challenge measure this: {{loop_with}} solved with them, and {{loop_alone}} without. "
         + (f"Counting only answers that use an entry, that is more than chance would give {mark('loop_entries_help')}." if n["loop_entries_help"] else f"Counting only answers that use an entry, that shows no help beyond chance {mark('loop_entries_help')}." + (r" With 25 or more solved without them, none could have shown \lm{P}{no\_help\_can\_show}." if many else ""))),
    ]


def waiting(date, checked):
    """nothing was opened by the day the paper goes to the reviewer."""
    state = "was finished" if checked else "was not finished"
    return [("paper/main.tex", r"Draft v4.8. Results marked \emph{pending} have not been opened or not been run.",
             rf"Draft v4.9, for review. Results marked \emph{{pending}} were still closed, or not yet run, on {date} December."),
            ("paper/sections/tests.tex", "We have not opened any of their results. The author first compares every record behind the 30 challenges with its source, without seeing our values or the models' answers.",
             f"We have not opened any of their results. The author first compares every record behind the 30 challenges with its source, without seeing our values or the models' answers. On {date} December this check {state}."
             + " We have already written the sentences that will report the results, one version for each way they can come out."),
            ("paper/sections/limits.tex", "Until they are opened, no test shows", f"On {date} December they were still closed. Until they are opened, no test shows")]


# --- putting them in --------------------------------------------------------------------------------------------------

def put(edits, n):
    files, lines = {}, []
    names = {k for k in n if k.startswith("loop_")}
    for f, old, new in edits:
        text = files.setdefault(f, (ROOT / f).read_text(encoding="utf-8"))
        found = old.findall(text) if isinstance(old, re.Pattern) else [old] * text.count(old)
        if len(found) != 1:
            sys.exit(f"{f}: found {len(found)} times, nothing changed: {str(old)[:90]}")
        plain = re.sub(r"\s*\\lm\{[A-Z]\}\{[^}]*\}", "", new)
        for part in re.split(r"[{}\\&\n]", re.sub(r"\{(loop_\w+)\}", r"<\1>", plain)):       # numbers.txt takes text without commands
            if "<loop_" in part:
                lines.append(re.sub(r"<(loop_\w+)>", r"{\1}", part).strip())
        files[f] = text.replace(found[0], re.sub(r"\{(loop_\w+)\}", lambda m: str(n[m[1]]) if m[1] in names else m[0], new))
    for f, text in files.items():
        (ROOT / f).write_text(text, encoding="utf-8")
    return lines


if __name__ == "__main__":
    if sys.argv[1] == "--waiting":
        put(waiting(sys.argv[2], sys.argv[3] == "yes"), {})
        sys.exit()
    module, n, run = copy_results(Path(sys.argv[1]).resolve())
    lines = put(texts(n, run), n)
    (ROOT / "Results/Loop.lean").write_text(module, encoding="utf-8")
    decls = ROOT / "scripts/Decls.lean"
    decls.write_text(decls.read_text(encoding="utf-8").replace("{ module := `Results.Counts }", "{ module := `Results.Counts }, { module := `Results.Loop }")
                     .replace(" `Results.Counts,", " `Results.Counts, `Results.Loop,"), encoding="utf-8")
    with open(ROOT / "scripts/numbers.txt", "a", encoding="utf-8") as f:
        f.write("\n# The tests of the loop\n" + "\n".join(dict.fromkeys(lines)) + "\n")
    print(json.dumps({**{k: v for k, v in n.items() if k.startswith("loop_")}, **run}, indent=1))
