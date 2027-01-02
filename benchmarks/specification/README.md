# One challenge: Lean that means what the request means

The challenge is in `Spec/Challenge.lean`, in plain words and in Lean. `Spec/Tricks.lean` proves that Lean which accepts everything, refuses everything or doesn't work always gets the worst score. The test is `evaluate.py` with the four instructions in `prompts/`, and is part of the challenge.

**Order**

1. `python3 evaluate.py practice` makes 5 open requests with their judged answers. Everyone who works on a method may read them. This step is also the trial of the test: if it shows a flaw, the test is changed now and not later.
2. `python3 evaluate.py hidden` makes the 50 hidden requests, locks them with a password that you choose, and writes both fingerprints into `Spec/Fixed.lean`. It shows only counts. Run it in your own terminal, and don't give the password to an AI.
3. Read `Spec/Challenge.lean` and certify it: `organum certify Understands`. Nothing below works before that.
4. `python3 runs.py alone` lets an AI work on it alone, and `python3 runs.py together` lets a person direct the same AI. `PLAN.md` says what is the same and what differs. `python3 runs.py prepare` checks beforehand that everything needed is there.
5. `python3 runs.py compare` uses both finished methods once on the hidden requests and opens both scores together.

For a method made in another way: `python3 evaluate.py try METHOD` scores it on the open requests, as often as you like. `run METHOD NAME` uses it once on the hidden requests and shows no score, and `open NAME ...` scores all attempts together. After that, a new attempt needs new requests.

**A method** is a folder with `method.py`. It defines `prompt(request, layout, ask)`, which returns the last thing that the AI is asked before it writes the Lean. `ask(text)` puts a question to the same AI, up to ten times per request. The folder may also have `Extra.lean`, with definitions that the Lean can use. `method.py` can't read files, run programs or use the network.

**Needed:** Python 3.10 or newer, the environment variable `OPENROUTER_API_KEY` for steps 1 and 2, and perhaps a free `OPENALEX_API_KEY`. From step 3 on, also Lean, the `organum` tool and a signed-in `claude`. Steps 2 and 5 need `openssl`, which comes with Git for Windows.

**What it can't show.** The judges are two AIs, so a good score means "right according to these two". Requests come from papers, so they are about research. Whoever knows the password could read the hidden requests, and nothing in the files can prove that nobody did. The list of facts that a method gets may hint at what matters, although the instructions forbid that; every attempt gets the same list.
