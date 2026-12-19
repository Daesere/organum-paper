"""MAT-READ-7a step 6: Sonnet writes the Lean from Opus's left decisions, for 3 dev papers drawn with seed 0; both versions are
judged on the same 30 records.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u sonnet7a.py write     the writer calls (resumable)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u sonnet7a.py judge     the judge calls, then sonnet.json
Sonnet sees the spec, the library of the paper's layer and the decisions of one section at a time; not the paper."""
import json
import os
import random
import re
import sys
from concurrent.futures import ThreadPoolExecutor

import run7a
import measure7a as M
import run6b
import score6b
from organum_harness import llm

DATA = run7a.DATA
PAPERS = M.PAPERS
THREE = random.Random(0).sample(sorted(k for k, p in PAPERS.items() if p["kind"] == "dev"), 3)
TASK = ("## Decisions to write\n\nAnother reader has read one section of a paper and decided what to record. Write the Lean for "
        "exactly these decisions: every entry of `observations`, as a record under the Lean name in `record`, no more and no fewer, "
        "with the entities, blocks, relations and claims they need. You are not given the paper: add nothing the entries do not say. "
        "Reply with the ```lean block only.\n\n```json\n%s\n```\n")


def write_paper(key: str):
    p = PAPERS[key]
    system, libs = run7a.library_of(p["layer"])
    carried = []
    for i in range(len(p["sections"])):
        name = f"S_{p['id']}_{i:02d}"
        state = run7a.STATE / f"{name}.json"
        if state.exists():
            carried += json.loads(state.read_text())["made"]
            continue
        decisions = M.reply_json(f"L_{p['id']}_{i:02d}")
        mods = libs + [c[0] for c in carried]
        tail = (run7a.EARLIER % "\n\n".join(c[2] for c in carried) if carried else "") + \
            TASK % json.dumps(decisions, ensure_ascii=False, indent=1)
        first = run7a.call(f"{name}.1", llm.SONNET, system, None, tail)["result"]
        lean = run6b.blocks(first, "lean")
        ok, out = run7a.compile_(lean, mods)
        res = {"key": key, "tag": "S", "i": i, "first_ok": ok, "repaired": None, "mods": mods}
        if not ok:
            user = llm.sub_prompt([{"role": "user", "content": tail}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": run6b.REPAIR % out[:30000]}])
            second = run7a.call(f"{name}.2", llm.SONNET, system, None, user)["result"]
            lean = run6b.blocks(second, "lean") or lean
            ok, out = run7a.compile_(lean, mods)
            res.update(repaired=ok)
        res.update(ok=ok, claims=None)
        res.update(run7a.modules_of(f"W7S_{p['id']}_{i:02d}", lean, mods, key))
        (run7a.FILES / f"{name}.lean").write_text(run7a.with_words(lean, mods))
        state.write_text(json.dumps(res, indent=1, ensure_ascii=False))
        carried += res["made"]
        run7a.log(f"{name} {'ok' if res['first_ok'] else 'repair ok' if res['repaired'] else 'FAILED'}")


def sonnet_obs(key: str) -> list:
    """Sonnet's records with the decision (entry of Opus's list) each stands for."""
    out = []
    p = PAPERS[key]
    for i in range(len(p["sections"])):
        got = M.listing(f"S_{p['id']}_{i:02d}")
        entries = [e for e in M.reply_json(f"L_{p['id']}_{i:02d}").get("observations") or [] if isinstance(e, dict)]
        for r, n in zip(got["records"], M.match_entries(got["records"], entries)):
            o = entries[n] if n is not None else {}
            out.append({"r": r, "quote": str(o.get("quote", "")), "f": o.get("fields") or {}, "entry": n, "section": i, "key": key,
                        "amount": M.amounts(r), "who": M.identity(r), "defs": got["words"]})
    return out


def judge():
    llm.SUB_LOG["path"] = str(DATA / "sub_command.log")
    M.J.REPLIES.mkdir(exist_ok=True)
    left = [o for k in THREE for o in M.load("L", k)]
    right = [o for k in THREE for o in sonnet_obs(k)]
    sample = random.Random(0).sample([o for o in left if M.numeric(o)], min(30, sum(map(M.numeric, left))))
    used, partner = set(), []
    for x in sample:
        def rank(j):
            y = right[j]
            return (y["entry"] == x["entry"] and x["entry"] is not None, y["amount"] == x["amount"],
                    y["r"]["name"].split(".")[-1] == x["r"]["name"].split(".")[-1])
        c = [j for j, y in enumerate(right) if j not in used and y["key"] == x["key"] and y["section"] == x["section"]
             and (rank(j)[0] and (rank(j)[1] or rank(j)[2]) or rank(j)[1] and rank(j)[2])]
        j = max(c, key=rank) if c else None
        used.add(j)
        partner.append(None if j is None else right[j])
    opus = M.field_judge(sample)
    found = [(k, y) for k, y in enumerate(partner) if y is not None]
    sonnet = M.field_judge([{**y, "quote": sample[k]["quote"], "f": sample[k]["f"]} for k, y in found])
    res = {"papers": THREE, "records": {"opus": len(left), "sonnet": len(right)}, "sampled": len(sample),
           "sonnet has the record": len(found), "opus": M.summarise(opus), "sonnet": M.summarise(sonnet),
           "opus on the records sonnet has": M.summarise([opus[k] for k, _ in found])}
    for tag, t in (("opus", "L"), ("sonnet", "S")):
        names = [f"{t}_{PAPERS[k]['id']}_{i:02d}" for k in THREE for i in range(len(PAPERS[k]["sections"]))]
        states = [json.loads((run7a.STATE / f"{n}.json").read_text()) for n in names]
        replies = [json.loads(f.read_text()) for n in names for f in run7a.REPLIES.glob(f"{n}.[12].json")]
        res[tag]["sections"] = len(names)
        res[tag]["first ok"] = sum(bool(s["first_ok"]) for s in states)
        res[tag]["failed"] = sum(not s["ok"] for s in states)
        res[tag]["cost"] = round(sum(j.get("total_cost_usd", 0) for j in replies), 2)
        res[tag]["output tokens"] = sum(j["usage"]["output_tokens"] for j in replies)
    (DATA / "sonnet.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("7a runs on the subscription route only (ORG_ROUTE=sub)")
    if sys.argv[1:] == ["write"]:
        print("papers", THREE)
        with ThreadPoolExecutor(3) as ex:
            list(ex.map(write_paper, THREE))
    elif sys.argv[1:] == ["judge"]:
        judge()
    else:
        sys.exit(__doc__)
