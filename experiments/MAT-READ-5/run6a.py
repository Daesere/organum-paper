"""MAT-READ-6a steps 3-4: one Opus call per section, compile, one repair call on errors, and code checks that change nothing.

  python3 -u run6a.py check                                        code only: a saved 5f record against the compile path
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run6a.py run   the calls (subscription only), then the code checks
  python3 -u run6a.py checks                                       the code checks again, from the saved replies
The calls have the harness's sub-route guards (llm.sub_command: no tools, fresh empty temp dir, minimal system prompt with the
constant part behind it, no settings). The whole JSON of every call is saved in ~/organum-data/mat-read-5/6a/replies/, and a
saved call is never made again."""
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import libindex, llm  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6a"
REPLIES = OUT / "replies"
FROZEN = DATA.parent / "mat-read-1d" / "frozen"
MAX_OUT = "128000"
WORK = libindex.Work(FROZEN, OUT / "work")
REPAIR = ("The file did not compile. The compiler said:\n```\n%s\n```\nReply with the whole corrected file in a ```lean block; "
          "repeat the ```json block only if it changes.")


def blocks(text: str, lang: str) -> str:
    found = re.findall(r"^```" + lang + r"[^\n]*\n(.*?)^```", text, re.S | re.M)
    return max(found, key=len) if found else ""


def call(name: str, head: str, user: str) -> dict:
    f = REPLIES / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": MAX_OUT})
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        system = Path(sd) / "system.txt"
        system.write_text(llm.SUB_SYSTEM + "\n\n" + head)
        cmd = llm.sub_command(llm.OPUS, str(system))
        llm._log_command_once(cmd)
        t = time.time()
        r = subprocess.run(cmd, input=user, cwd=d, env=env, capture_output=True, text=True, timeout=3600)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        (REPLIES / f"{name}.failed.txt").write_text(r.stdout + "\n--- stderr ---\n" + r.stderr)
        sys.exit(f"STOPPED {name}: no JSON reply (exit {r.returncode}): {(r.stderr or r.stdout)[:600]}")
    j["seconds"] = round(time.time() - t)
    if j.get("is_error") or not j.get("result"):
        (REPLIES / f"{name}.failed.txt").write_text(json.dumps(j, indent=1))
        sys.exit(f"STOPPED {name}: {json.dumps(j)[:900]}")
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(name, f"done in {j['seconds']}s; turns {j.get('num_turns')}; stop {j.get('stop_reason')}; in {u.get('input_tokens')} "
          f"out {u.get('output_tokens')} write {u.get('cache_creation_input_tokens')} read {u.get('cache_read_input_tokens')}", flush=True)
    return j


def compile_(src: str) -> tuple[bool, str]:
    if not src.strip():
        return False, "no lean block in the reply"
    return WORK.check(src, timeout=1800)


def one(x: dict) -> dict:
    first = call(f"{x['key']}.1", x["head"], x["tail"])["result"]
    lean = blocks(first, "lean")
    ok, out = compile_(lean)
    res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-20000:], "repaired": None}
    if not ok:
        user = llm.sub_prompt([{"role": "user", "content": x["tail"]}, {"role": "assistant", "content": first},
                               {"role": "user", "content": REPAIR % out[:30000]}])
        second = call(f"{x['key']}.2", x["head"], user)["result"]
        lean2 = blocks(second, "lean")
        ok2, out2 = compile_(lean2)
        res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-20000:])
    (OUT / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print(x["key"], "compile:", "ok" if ok else f"failed ({res['first_errors']} errors), repair " + ("ok" if res["repaired"] else "failed"), flush=True)
    return res


def final(x: dict) -> tuple[str, dict]:
    """(the Lean file, the JSON) that stand for a section: the repair's where it gave one."""
    texts = [json.loads(f.read_text())["result"] for f in sorted(REPLIES.glob(f"{x['key']}.[12].json"))]
    lean = [b for b in (blocks(t, "lean") for t in texts) if b][-1]
    js = [b for b in (blocks(t, "json") for t in texts) if b][-1]
    return lean, llm.parse_json("```json\n" + js + "```")


def section_numbers(k: str, part: str) -> list[str]:
    """The number tokens of a section's text. LaTeX commands whose argument is a key or a length are cut first."""
    if k == "2104.10991":
        part = re.sub(r"\\(cite|ref|eqref|label|includegraphics|vspace|hspace)\*?(\[[^\]]*\])?\{[^}]*\}", " ", part)
        part = re.sub(r"\\multicolumn\{\d+\}\{[^}]*\}|\\begin\{tabular\*?\}\{[^}]*\}|\[\s*-?[\d.]+\s*(cm|mm|pt|em|ex|in)\s*\]", " ", part)
    return re.findall(r"(?<![\d.])\d+(?:\.\d+)?", part.replace("{,}", ""))


def flat(s: str) -> str:
    return re.sub(r"\s+", "", s)


def checks():
    prompts = json.loads((OUT / "prompts.json").read_text())
    out = {}
    for x in prompts:
        lean, js = final(x)
        obs, gone = js.get("observations") or [], js.get("not_recorded") or []
        said = " ".join(str(o.get("quote", "")) + " " + str((o.get("fields") or {}).get("value", "")) for o in obs)
        said += " " + " ".join(str(o.get("quote", "")) for o in gone)
        have = set(section_numbers("", said))
        nums = section_numbers(x["paper"], x["section"])
        missing = sorted({n for n in nums if n not in have}, key=float)
        bad = [{"record": o.get("record"), "value": (o.get("fields") or {}).get("value"), "quote": o.get("quote")} for o in obs
               if str((o.get("fields") or {}).get("value", "")) and flat(str(o["fields"]["value"])) not in flat(str(o.get("quote", "")))]
        names = set(re.findall(r"^(?:noncomputable\s+)?(?:def|abbrev|theorem|lemma|structure|inductive)\s+([^\s:({\[]+)", lean, re.M))
        short = {n.split(".")[-1] for n in names}
        unnamed = [o.get("record") for o in obs if str(o.get("record", "")).split(".")[-1] not in short]
        paper = flat(x["head"])
        out[x["key"]] = {
            "observations": len(obs), "not_recorded": len(gone), "ambiguous": js.get("ambiguous_in_spec") or [],
            "numbers_in_section": len(set(nums)), "numbers_missing": missing, "value_not_in_quote": bad,
            "record_not_in_lean": unnamed, "quotes_not_verbatim": sum(flat(str(o.get("quote", ""))) not in paper for o in obs),
            "forbidden_words": re.findall(r"\b(sorry|admit|native_decide)\b|^\s*(axiom)\b", lean, re.M),
            "lean_chars": len(lean)}
        r = out[x["key"]]
        print(x["key"], {a: (len(b) if isinstance(b, list) else b) for a, b in r.items()})
        (OUT / f"{x['key']}.lean").write_text(lean)
        (OUT / f"{x['key']}.json").write_text(json.dumps(js, indent=1, ensure_ascii=False))
    (OUT / "checks.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))


def check():
    d = json.loads((DATA / "5f" / "read_r1" / "2104.10991.json").read_text())
    r = next(r for r in d["records"] if r["item"] == "T3r8c2.v1")
    t, e = r["types"], r["exprs"]
    src = ("import Reading.All6a\n\ndef checkSrc : Organum.Source := ⟨1⟩\n\n"
           f"def {r['name']} : Organum.Obs {t['S']} {t['P']} {t['C']} {t['M']} {r['unit_expr']} :=\n  {{ id := ⟨1⟩, subject := {e['subject']}, "
           f"property := {e['property']}, conditions := {e['conditions']},\n    method := {e['method']}, value := ⟨{r['v']}⟩, source := checkSrc, "
           f"kind := .{r['obs_kind']}, derivedFrom := [] }}\n\n#check {r['name']}\n")
    t0 = time.time()
    ok, out = compile_(src)
    print("compiles" if ok else "DOES NOT COMPILE", f"in {time.time() - t0:.0f}s", out[:1500])


def run():
    REPLIES.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    prompts = {x["key"]: x for x in json.loads((OUT / "prompts.json").read_text())}
    for paper_first in (["P1-results", "P1-pt"], ["P2-2.1.2", "P2-2.4"]):
        keys = [k for k in prompts if prompts[k]["paper"] == prompts[paper_first[0]]["paper"]]
        one(prompts[paper_first[0]])
        one(prompts[paper_first[1]])
        u = json.loads((REPLIES / f"{paper_first[1]}.1.json").read_text()).get("usage") or {}
        if not u.get("cache_read_input_tokens"):
            sys.exit("STOPPED: the second call read nothing from the cache")
        with ThreadPoolExecutor(3) as ex:
            list(ex.map(lambda k: one(prompts[k]), [k for k in keys if k not in paper_first]))
    checks()


if __name__ == "__main__":
    mode = sys.argv[1:]
    if mode == ["check"]:
        check()
    elif mode == ["checks"]:
        checks()
    elif mode != ["run"]:
        sys.exit(__doc__)
    elif os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("6a runs on the subscription route only (ORG_ROUTE=sub)")
    else:
        run()
