"""MAT-READ-5b: stage 2 alone on bench5a's 60 numbers, five arms, 3 samples each. A sample is one stage-2 pass of 4d's reader (per
paper: 3 block calls, the vote, 1 numbers call, and a second numbers call for numbers left out). No definitions, stage 4 or judge.

  python3 -u run5b.py check      code only: the frozen inputs, the blocks an arm changes, the cut index's reach
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run5b.py run
Each (arm, sample, paper) is saved in ~/organum-data/mat-read-5/5b/ with its answers and tokens (a finished one is not run again);
every reply in replies.jsonl. Writes answers5b.json beside this file."""
import hashlib
import json
import os
import sys
import tempfile
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = Path.home() / "organum-data" / "mat-read-5" / "5b"
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="run5b-")
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))
import run4d  # noqa: E402  (4d's labels, retired words, and the harness path)
from run4c import run3d, run3p  # noqa: E402
from organum_harness import libindex, llm, staged_3d, staged_5b  # noqa: E402
import bench5a  # noqa: E402
from words5a import SLOTS, resolver  # noqa: E402

PAPERS, SAMPLES = run3d.PAPERS, (1, 2, 3)
A0 = dict(fill=False, own_method=False)            # both rules are the reader's default since 5c
A1 = dict(A0, fill=True)
A2 = dict(A1, own_method=True)
ARMS = {"A0": (A0, llm.HAIKU), "A1": (A1, llm.HAIKU), "A2": (A2, llm.HAIKU), "A3": (A2, llm.SONNET), "A4": (dict(A2, cut=True), llm.HAIKU)}
BENCH = json.loads((HERE / "bench5a.json").read_text())


def reader(arm, k, L, known, tag):
    switches, model = ARMS[arm]
    staged_3d.Reader3d = staged_5b.Reader5b                  # run3p.reader builds this class
    work = libindex.Work(run3d.FROZEN, Path(os.environ["ORG3D_D"]) / tag / k)
    r = run3p.reader(k, "r1", work, BENCH["papers"][k]["stage1_labels"], known=known)
    run3d.adopt_all(r, L)
    r.trim = False                                            # the reader's default since 5e; 5b-5d's arms set it themselves
    for name, on in switches.items():
        setattr(r, name, on)
    ids = {n["id"] for n in BENCH["numbers"] if n["paper"] == k}
    r.items = [it for it in r.items if it["kind"] == "data" and it["status"] is None and it["id"] in ids]
    assert len(r.items) == len(ids), (k, len(r.items), len(ids))
    ask = r.m.json
    r.m.json = lambda stage, _, prompt, _m=model, _a=ask: _a(stage, _m, prompt)
    return r


def check(L, known):
    frozen = {p["paper"]: p["blocks_prompt"] for p in bench5a.prompts(BENCH)}
    for k in PAPERS:
        r = reader("A0", k, L, known, "check")
        assert r.work.index_lines(members=r.members) == BENCH["index"] and r.unit_block() == BENCH["unit_block"]
        assert r.methods == BENCH["papers"][k]["methods"]
        live, idx = r.items, BENCH["index"]
        assert len(r.block_batches(live)) == 1 and r.block_prompt("", live, idx) == frozen[k], f"{k}: not bench5a's prompt"
        print(k, len(live), "numbers,", len(r.block_batches_of(live)), "blocks; A0's block prompt is bench5a.prompts()'s,", len(frozen[k]), "chars")
        two = reader("A2", k, L, known, "check2")
        hit = {b: two.several_methods(b) for b in dict.fromkeys(two.block_id(it["unit"]) for it in two.items)}
        print("  A2 sets no block method in:", {b: v for b, v in hit.items() if v} or "none")
        four = reader("A4", k, L, known, "check4")
        cut = four.near(four.items, idx).splitlines()
        names = {ln.split(" | ")[1] for ln in cut}
        res = resolver({q: {} for q in BENCH["words"]}, BENCH["retired"])
        reach = {s: [0, 0] for s in SLOTS}
        for n in BENCH["numbers"]:
            if n["paper"] != k:
                continue
            for s in SLOTS:
                words = [w for w in n["acceptable"][s] if w not in ("none", "new")]
                if words:
                    reach[s][1] += 1
                    reach[s][0] += any(res(w) in names for w in words)
        print(f"  A4 index: {len(cut)} of {len(idx.splitlines())} lines; numbers with an acceptable library word still listed:",
              {s: f"{a} of {b}" for s, (a, b) in reach.items()})


def one(job, L, known, lock):
    arm, i, k = job
    out = OUT / f"{arm}_{i}_{k}.json"
    if out.exists():
        return
    r = reader(arm, k, L, known, f"{arm}_{i}")
    call = r.m.call

    def prompt_tokens():
        return sum(v[k] for v in r.m.snapshot().values() for k in ("input_tokens", "cache_write_tokens", "cache_read_tokens"))

    def saved(stage, model, content, *, msgs=None, **kw):
        before = prompt_tokens()
        text = call(stage, model, content, msgs=msgs, **kw)
        prompt = msgs[0]["content"] if msgs else content
        with lock, (OUT / "replies.jsonl").open("a") as f:
            f.write(json.dumps({"arm": arm, "sample": i, "paper": k, "model": model,
                                "prompt_sha": hashlib.sha256(str(prompt).encode()).hexdigest()[:16],
                                "prompt_tokens": prompt_tokens() - before, "reply": text}, ensure_ascii=False) + "\n")
        return text

    r.m.call = saved
    r.stage2()
    answers = {f"{k}/{it['id']}": (it["s2"].get("words") or {}) for it in r.items if "s2" in it}
    out.write_text(json.dumps({"answers": answers, "tokens": r.m.snapshot(), "usd": r.m.cost()}, indent=1, ensure_ascii=False) + "\n")
    print("done", arm, i, k, f"{len(answers)} of {len(r.items)} numbers", f"${r.m.cost():.3f}", flush=True)


def main(cmd):
    L, known = run3d.layer()
    if cmd == "check":
        return check(L, known)
    if run3d.ROUTE != "sub":
        sys.exit("5b runs on the subscription route only (ORG_ROUTE=sub)")
    OUT.mkdir(parents=True, exist_ok=True)
    llm.CALL_LOG["path"] = str(OUT / "calls.jsonl")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    lock = threading.Lock()
    jobs = [(a, i, k) for a in ARMS for i in SAMPLES for k in PAPERS]
    try:
        with ThreadPoolExecutor(6) as ex:
            list(ex.map(lambda j: one(j, L, known, lock), jobs))
    except llm.UsageLimit as e:
        sys.exit(f"USAGE LIMIT ({e}); finished runs are saved: run the same command again")
    answers = {a: [{n: w for k in PAPERS for n, w in json.loads((OUT / f"{a}_{i}_{k}.json").read_text())["answers"].items()} for i in SAMPLES] for a in ARMS}
    (HERE / "answers5b.json").write_text(json.dumps(answers, indent=1, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] not in (["check"], ["run"]):
        sys.exit(__doc__)
    main(sys.argv[1])
