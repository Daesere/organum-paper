"""Fig. 2(a) cutoff test (runs/fig2a-cutoff/LOCK-draft.md): does a language model's lead over a no-recall
registry rate shrink on trials that completed after its training cutoff?

The model is OpenAI's GPT-4o (snapshot gpt-4o-2024-08-06, knowledge cutoff 1 Oct 2023), called through
OpenRouter, pinned to the OpenAI provider, fallbacks off, no web search. GPT-4.1 (gpt-4.1-2025-04-14,
cutoff 1 Jun 2024) is the one fallback, under the rule in the lock. Both are shut down on 14 Jan 2027.

Trials: every usable trial of the frozen 18 Dec rows with results first posted 2023-07-01..2026-12-18,
less the 30 prompt-development trials. 100 of those completed before the GPT-4o cutoff are drawn (seed)
for the lead check and are left out of the main test.

    python cutoff.py build  OUT SNAP_2026-12-18          # here: pool, records, completion dates, lead draw, registry rates + Lean
    python cutoff.py stated OUT MODEL smoke              # BEFORE the lock: 3 prompt-development trials (not in the pool), ~$0.03
    python cutoff.py stated OUT MODEL lead [--smoke 3] [--workers 8] [--cap 25]   # Thomas's machine, OPENROUTER_API_KEY
    python cutoff.py lead   OUT MODEL                    # lead check: writes lead-MODEL.json with go / stop
    python cutoff.py stated OUT MODEL main [...]         # refuses unless lead-MODEL.json says go
    python cutoff.py inside OUT MODEL                    # MODEL inside Organum (adjustedIn, 2-fold cross-fit) + Lean
    python cutoff.py score  OUT MODEL                    # refuses unless LOCK.md is LOCKED and files unchanged
    MODEL is gpt-4o or gpt-4.1. --fake (any command that calls the model) uses simulated replies, no network.
"""
import gzip, hashlib, json, math, os, random, statistics as stt, sys, threading, time, urllib.request, urllib.error
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parent / "reader"))
import arms as A  # noqa: E402
from retest import predict  # noqa: E402
from opus_in_organum import adjusted  # noqa: E402
from fresh import calib, sha, jl  # noqa: E402

ROWS = HERE / "rows.jsonl"
ROWS_SHA = "c9ef9f54"
DEV30 = HERE.parent / "runs/fig2a-dev/dev30.json"
LOCK = HERE.parent / "runs/fig2a-cutoff"
POOL_FROM, POOL_TO = "2023-07-01", "2026-12-18"     # results first posted in [POOL_FROM, POOL_TO]
M = 50
SEED = 20261224
N_LEAD = 100
LEAD_MIN = 0.04            # go only if the lead on the 100 is >= this and its 95% lower bound > 0
B = 10000                  # bootstrap resamples and permutation shuffles
MODELS = {   # OpenRouter id, knowledge cutoff (maker's docs; month compared with completion YYYY-MM), USD per token in / out
    "gpt-4o": {"id": "openai/gpt-4o-2024-08-06", "cutoff": "2023-10", "price": (2.5e-6, 10e-6)},
    "gpt-4.1": {"id": "openai/gpt-4.1-2025-04-14", "cutoff": "2024-06", "price": (2e-6, 8e-6)},
}
URL = "https://openrouter.ai/api/v1/chat/completions"
MAX_TOKENS, TEMPERATURE = 2000, 0
CALL_MAX_USD = 0.03        # the cap keeps this much headroom per call in flight


def rows():
    assert sha(ROWS).startswith(ROWS_SHA), "the frozen 18 Dec rows changed"
    return jl(ROWS)


def pool():
    dev = set(json.loads(DEV30.read_text()))
    return sorted((r for r in rows() if POOL_FROM <= r["results_posted"] <= POOL_TO and r["nct"] not in dev), key=lambda r: r["nct"])


def windows():
    """Half-year windows over the pool; each trial's registry rate is fitted on trials posted before its window opens."""
    out, y, h = [], 2023, 2
    while True:
        a = f"{y}-{'01' if h == 1 else '07'}-01"
        if a > POOL_TO:
            return out
        y2, h2 = (y, 2) if h == 1 else (y + 1, 1)
        out.append((a, f"{y2}-{'01' if h2 == 1 else '07'}-01")); y, h = y2, h2


def month(d):
    return (d or "")[:7]


def groups(out, model):
    """Main-test trials (pool less the lead draw) with a completion date, split at MODEL's cutoff."""
    out = Path(out); comp = json.loads((out / "completion.json").read_text())
    lead = set(json.loads((out / "lead-draw.json").read_text())["trials"])
    cut = MODELS[model]["cutoff"]
    main = [r["nct"] for r in pool() if r["nct"] not in lead]
    dated = [n for n in main if comp.get(n)]
    return {"main": main, "undated": [n for n in main if not comp.get(n)],
            "before": [n for n in dated if month(comp[n]) < cut], "after": [n for n in dated if month(comp[n]) >= cut]}


# ---------------------------------------------------------------- build (here, no model)

def cmd_build(out, snap):
    out, snap = Path(out), Path(snap); (out / "lean").mkdir(parents=True, exist_ok=True)
    P = pool(); keep = {r["nct"] for r in P}; regs, comp, dev = {}, {}, {}
    D = sorted(json.loads(DEV30.read_text()))[:3]           # pre-lock smoke: 3 prompt-development trials, outside the pool
    for pg in json.loads((snap / "manifest.json").read_text())["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            ps = s["protocolSection"]; n = ps["identificationModule"]["nctId"]
            if n in D:
                dev[n] = A.registration(s)
            if n in keep:
                regs[n] = A.registration(s)
                comp[n] = (ps.get("statusModule", {}).get("primaryCompletionDateStruct") or {}).get("date")
    assert set(regs) == keep, f"missing {sorted(keep - set(regs))[:5]}"
    (out / "registrations.json.gz").write_bytes(gzip.compress(json.dumps(regs, sort_keys=True).encode(), mtime=0))
    assert len(dev) == 3
    (out / "smoke-registrations.json").write_text(json.dumps(dev, indent=1, sort_keys=True))
    (out / "completion.json").write_text(json.dumps(comp, indent=0, sort_keys=True))
    # lead draw: completed before the GPT-4o cutoff (so also before GPT-4.1's)
    elig = sorted(n for n in keep if comp.get(n) and month(comp[n]) < MODELS["gpt-4o"]["cutoff"])
    draw = sorted(random.Random(SEED).sample(elig, N_LEAD))
    (out / "lead-draw.json").write_text(json.dumps({"seed": SEED, "from": len(elig), "trials": draw}, indent=1))
    # registry rate (no recall): shrunkRate M = 50, rolling half-years, one certificate per trial
    R, q, Reg = rows(), json.dumps, {}
    for k, (a, b) in enumerate(windows()):
        E = [r for r in R if r["results_posted"] < a]
        W = [r for r in P if a <= r["results_posted"] < b]
        L = ["import Lewis2026", "", f"namespace Organum.Fig2aCutoff.W{k}", "open Organum", "",
             "set_option maxRecDepth 200000 in", f"/-- earlier trials: results first posted before {a}. -/",
             "def earlier : List TrialRecord := ["]
        L.append(",\n".join(f"  ⟨⟨{q(r['phase'])}, {q(r['condition'])}, {q(r['intervention'])}⟩, "
                             f"{'true' if r['excludes_null'] else 'false'}⟩" for r in E))
        L.append("]\n")
        for t in W:
            d = predict(E, t, M)
            x = f"⟨{q(t['phase'])}, {q(t['condition'])}, {q(t['intervention'])}⟩"
            Reg[t["nct"]] = {"p": float(d["p"]), "exact": f"{d['p'].numerator}/{d['p'].denominator}", "similar": d["n"], "window": a}
            L.append(f"theorem r_{t['nct']} : shrunkRate earlier {x} {M} = {d['p'].numerator}/{d['p'].denominator} := by decide +kernel")
        L.append(f"\nend Organum.Fig2aCutoff.W{k}")
        (out / "lean" / f"CutoffW{k}.lean").write_text("\n".join(L))
        print(a, b, "earlier", len(E), "window", len(W), file=sys.stderr)
    assert set(Reg) == keep
    (out / "registry.json").write_text(json.dumps(Reg, indent=1))
    s = {"pool": len(P), "undated": sum(not comp[n] for n in keep), "lead_draw_from": len(elig)}
    for m in MODELS:
        g = groups(out, m); s[m] = {k: len(v) for k, v in g.items()}
    (out / "counts.json").write_text(json.dumps(s, indent=1)); print(json.dumps(s))


# ---------------------------------------------------------------- calls (Thomas's machine)

class Stop(Exception):
    pass


FIRST = []                 # the first reason a run stopped, reported instead of "run stopping"


def openrouter(model, prompt, user, key):
    body = {"model": MODELS[model]["id"], "messages": [{"role": "system", "content": prompt}, {"role": "user", "content": user}],
            "temperature": TEMPERATURE, "seed": SEED, "max_tokens": MAX_TOKENS,
            "provider": {"order": ["openai"], "allow_fallbacks": False}, "usage": {"include": True}}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {"Authorization": f"Bearer {key}", "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as f:
        r = json.loads(f.read())
    if "error" in r:
        raise RuntimeError(str(r["error"])[:300])
    return r


def fake(model, prompt, user, key):
    """Stand-in reply: no network. Before the cutoff it 'recalls' the outcome noisily; after, it guesses."""
    rec = json.loads(user.split("```json\n", 1)[1].rsplit("```", 1)[0])
    n = FAKE_ID[rec_key(rec)]; rng = random.Random(f"{n}{model}")
    y, before = FAKE_Y[n], month(FAKE_COMP.get(n)) < MODELS[model]["cutoff"]
    mode = os.environ.get("CUTOFF_FAKE", "")      # stand-in failure checks: nolead, wrongmodel, otherprovider, cutoff
    before = before and mode != "nolead"
    p = (0.8 if y else 0.2) + rng.uniform(-0.15, 0.15) if before and rng.random() < 0.6 else rng.uniform(0.2, 0.8)
    if rng.random() < 0.01:
        text = "I cannot tell."        # a reply with no answer: counted as 0.5
    else:
        text = f"Stand-in.\n```json\n{json.dumps({'p': round(p, 2), 'recognised': before and rng.random() < 0.5})}\n```"
    pt, ct = 1250, 600
    return {"id": f"fake-{n}", "model": "openai/gpt-4o" if mode == "wrongmodel" else MODELS[model]["id"],
            "provider": "Azure" if mode == "otherprovider" else "OpenAI", "system_fingerprint": "fake",
            "choices": [{"message": {"content": text}, "finish_reason": "length" if mode == "cutoff" else "stop"}],
            "usage": {"prompt_tokens": pt, "completion_tokens": ct, "cost": pt * MODELS[model]["price"][0] + ct * MODELS[model]["price"][1]}}


FAKE_ID, FAKE_Y, FAKE_COMP = {}, {}, {}


def rec_key(rec):
    return hashlib.sha256(json.dumps(rec, sort_keys=True).encode()).hexdigest()


def call_cost(model, r):
    u = r.get("usage", {}); pi, po = MODELS[model]["price"]
    return max(float(u.get("cost") or 0), u.get("prompt_tokens", 0) * pi + u.get("completion_tokens", 0) * po)


def clear_crash_damage(d):
    """A hard crash (the whole machine) can leave a call file empty or cut off, or a .tmp file. Move those
    aside (never delete) and log them, so the call is made again; a call file that parses is kept."""
    q = d.parent / f"{d.name}-crash-quarantine"; moved = []
    for f in sorted(d.glob("*")):
        bad = f.suffix == ".tmp"
        if not bad:
            try:
                bad = "text" not in json.loads(f.read_text())
            except (ValueError, UnicodeDecodeError):
                bad = True
        if bad:
            q.mkdir(exist_ok=True); f.rename(q / f.name); moved.append(f.name)
    if moved:
        with open(q / "log.jsonl", "a") as g:
            g.write(json.dumps({"at": time.strftime("%FT%T"), "moved": moved}) + "\n")
        print(f"moved {len(moved)} crash-damaged call files to {q.name} (logged); they are called again", file=sys.stderr)


def spent(out, model):
    d = Path(out) / "calls" / model
    return sum(json.loads(f.read_text())["usd"] for f in d.glob("*.json")) if d.exists() else 0.0


def parse(text):
    import llm
    try:
        j = llm.parse_json(text); p = float(j["p"]); p = p if 0 <= p <= 1 else None
        rec = j.get("recognised"); rec = rec if isinstance(rec, bool) else None
    except (ValueError, KeyError, TypeError, AttributeError, IndexError):
        p, rec = None, None
    return p, rec


BACKOFF = [30, 120, 300]


def cmd_stated(out, model, phase, smoke=None, workers=8, cap=25.0, use_fake=False):
    """Resumable and parallel: one saved file per call, written only after a good reply; a rerun skips
    saved calls. Stops (keeping every saved call) on: a served model other than the pinned snapshot, a
    provider other than OpenAI, the spend cap (all calls of MODEL in OUT, both phases), a reply cut off
    by the token limit, or a call that still fails after 3 retries."""
    from concurrent.futures import ThreadPoolExecutor, as_completed
    out = Path(out); d = out / "calls" / (model + ("-smoke" if phase == "smoke" else "")); d.mkdir(parents=True, exist_ok=True)
    if model not in MODELS:
        sys.exit(f"unknown model {model}")
    clear_crash_damage(d)
    if model == "gpt-4.1" and phase != "smoke":
        L4o = out / "lead-gpt-4o.json"
        failed = L4o.exists() and not json.loads(L4o.read_text())["go"]
        if not (failed or (out / "GPT4O-UNAVAILABLE.md").exists()):
            sys.exit("refused: GPT-4.1 runs only if GPT-4o's lead check said stop, or GPT-4o could not be served "
                     "before any main call (GPT4O-UNAVAILABLE.md); lock, fallback rule")
    records = json.loads(gzip.decompress((out / "registrations.json.gz").read_bytes()))
    lead = json.loads((out / "lead-draw.json").read_text())["trials"]
    if phase == "smoke":                 # before the lock: 3 prompt-development trials (not in the pool), checks the wiring
        records = json.loads((out / "smoke-registrations.json").read_text()); ids = sorted(records)
    elif phase == "lead":
        ids = lead
    elif phase == "main":
        L = out / f"lead-{model}.json"
        if not L.exists() or not json.loads(L.read_text())["go"]:
            sys.exit(f"refused: lead-{model}.json is missing or says stop")
        ids = groups(out, model)["main"]
    else:
        sys.exit("phase is smoke, lead or main")
    if smoke:
        ids, workers = ids[:int(smoke)], 1
    key = os.environ.get("OPENROUTER_API_KEY", "")
    if not key and not use_fake:
        sys.exit("set OPENROUTER_API_KEY")
    if use_fake:
        if phase == "smoke":
            sys.exit("the smoke phase is the real wiring check; it has no stand-in")
        R = {r["nct"]: r for r in rows()}; comp = json.loads((out / "completion.json").read_text())
        for n, rec in records.items():
            FAKE_ID[rec_key(rec)] = n; FAKE_Y[n] = int(R[n]["excludes_null"]); FAKE_COMP[n] = comp.get(n)
    fn = fake if use_fake else openrouter
    prompt = (HERE / "stated.md").read_text()
    stop, lock = threading.Event(), threading.Lock()
    budget = {"spent": spent(out, model), "in_flight": 0}

    def one(n):
        try:
            one_(n)
        except BaseException as e:
            with lock:
                if not isinstance(e, Stop) or str(e) != "run stopping":
                    FIRST.append(f"{n}: {type(e).__name__}: {e}")
            raise

    def one_(n):
        f = d / f"{n}.json"
        if f.exists():
            return
        with lock:
            if budget["spent"] + (budget["in_flight"] + 1) * CALL_MAX_USD > cap:
                stop.set(); raise Stop(f"spend cap ${cap} reached (${budget['spent']:.2f} saved)")
            budget["in_flight"] += 1
        try:
            for k in range(len(BACKOFF) + 1):
                if stop.is_set():
                    raise Stop("run stopping")
                try:
                    r = fn(model, prompt, "```json\n" + json.dumps(records[n], indent=1) + "\n```", key)
                    break
                except urllib.error.HTTPError as e:
                    if e.code in (401, 402, 403, 404):          # bad key, no credit, refused, model gone: stop
                        stop.set(); raise Stop(f"HTTP {e.code}: {e.read()[:300]!r}")
                    if k == len(BACKOFF):
                        stop.set(); raise
                except (RuntimeError, OSError, ValueError):
                    if k == len(BACKOFF):
                        stop.set(); raise
                time.sleep(BACKOFF[k])
            if r.get("model") != MODELS[model]["id"]:
                stop.set(); raise Stop(f"asked for {MODELS[model]['id']}, served {r.get('model')}")
            if (r.get("provider") or "").lower() != "openai":
                stop.set(); raise Stop(f"served by provider {r.get('provider')}, not OpenAI")
            ch = r["choices"][0]
            if ch.get("finish_reason") not in ("stop", None):
                stop.set(); raise Stop(f"{n}: reply ended with {ch.get('finish_reason')}")
            usd = call_cost(model, r)
            rec = {"text": ch["message"]["content"], "served_model": r["model"], "provider": r["provider"],
                   "system_fingerprint": r.get("system_fingerprint"), "id": r.get("id"), "usage": r.get("usage"), "usd": usd}
            tmp = f.with_suffix(".tmp"); tmp.write_text(json.dumps(rec, indent=1)); os.replace(tmp, f)
            with lock:
                budget["spent"] += usd
        finally:
            with lock:
                budget["in_flight"] -= 1

    failure = None
    with ThreadPoolExecutor(workers) as ex:
        futs = {ex.submit(one, n): n for n in ids}
        for fu in as_completed(futs):
            try:
                fu.result()
            except BaseException:
                failure = True
                stop.set()
    preds = {}
    for n in ids:
        f = d / f"{n}.json"
        if f.exists():
            r = json.loads(f.read_text()); p, rec = parse(r["text"])
            preds[n] = {"p": p, "recognised": rec, "usd": r["usd"]}
    summary = {"model": model, "phase": phase, "asked": len(ids), "saved": len(preds), "no_answer": sum(v["p"] is None for v in preds.values()),
               "recognised": sum(v["recognised"] is True for v in preds.values()), "usd_this_phase": round(sum(v["usd"] for v in preds.values()), 3),
               "usd_model_total": round(spent(out, model), 3), "cap": cap, "smoke": bool(smoke), "fake": use_fake}
    print(json.dumps(summary))
    if failure:
        sys.exit(f"STOPPED ({FIRST[0] if FIRST else 'unknown'}). Saved calls are kept; run the same command again to resume.")
    if not smoke and phase != "smoke" and len(preds) == len(ids):
        (out / f"stated-{model}-{phase}.json").write_text(json.dumps(preds, indent=1))


# ---------------------------------------------------------------- statistics

def outcomes():
    return {r["nct"]: int(r["excludes_null"]) for r in rows()}


def stated_p(S, n):
    return S[n]["p"] if S[n]["p"] is not None else 0.5


def mean_ci(xs, rng):
    bs = sorted(stt.mean(rng.choice(xs) for _ in xs) for _ in range(B))
    return [round(bs[int(0.025 * B)], 4), round(bs[int(0.975 * B)], 4)]


def drop(lead, before, after, rng):
    """lead[n] = registry squared error minus model squared error (positive: the model is better).
    drop = mean lead before minus mean lead after. Bootstrap within groups; two-sided permutation p."""
    f = lambda a, b: stt.mean(lead[n] for n in a) - stt.mean(lead[n] for n in b)
    obs = f(before, after)
    bs = sorted(f([rng.choice(before) for _ in before], [rng.choice(after) for _ in after]) for _ in range(B))
    pool_, na, k = before + after, len(before), 0
    for _ in range(B):
        rng.shuffle(pool_); k += abs(f(pool_[:na], pool_[na:])) >= abs(obs) - 1e-12
    return {"lead_before": round(stt.mean(lead[n] for n in before), 4), "lead_after": round(stt.mean(lead[n] for n in after), 4),
            "drop": round(obs, 4), "ci95": [round(bs[int(0.025 * B)], 4), round(bs[int(0.975 * B)], 4)],
            "permutation_p": round((k + 1) / (B + 1), 4), "n_before": len(before), "n_after": len(after)}


def cmd_lead(out, model):
    out = Path(out); S = json.loads((out / f"stated-{model}-lead.json").read_text())
    Reg = json.loads((out / "registry.json").read_text()); Y = outcomes()
    ids = json.loads((out / "lead-draw.json").read_text())["trials"]
    lead = [(Reg[n]["p"] - Y[n]) ** 2 - (stated_p(S, n) - Y[n]) ** 2 for n in ids]
    m, ci = stt.mean(lead), mean_ci(lead, random.Random(SEED))
    go = m >= LEAD_MIN and ci[0] > 0
    res = {"model": model, "n": len(ids), "lead": round(m, 4), "ci95": ci, "rule": f"go if lead >= {LEAD_MIN} and 95% lower bound > 0",
           "go": go, "no_answer": sum(S[n]["p"] is None for n in ids), "recognised": sum(S[n]["recognised"] is True for n in ids),
           "brier_model": round(stt.mean((stated_p(S, n) - Y[n]) ** 2 for n in ids), 4),
           "brier_registry": round(stt.mean((Reg[n]["p"] - Y[n]) ** 2 for n in ids), 4)}
    (out / f"lead-{model}.json").write_text(json.dumps(res, indent=1)); print(json.dumps(res, indent=1))
    if not go:
        print(f"STOP: {model} has no lead to lose on trials before its cutoff, so the cutoff test cannot be run with it."
              + (" Under the lock, GPT-4.1 may now run its own lead check." if model == "gpt-4o" else " The test ends here."))


def frame(model, rec):
    f = {"model": f"{MODELS[model]['id']} (OpenRouter, OpenAI provider, temperature {TEMPERATURE})", "prompt": "fig2a/stated.md (v2)",
         "record": "arms.registration (anonymised)",
         "trials": f"Fig. 2(a) frame: completed interventional Phase 2-4, results first posted {POOL_FROM}..{POOL_TO}",
         "outcome": "first primary two-group two-sided 95% CI excludes the null (extract.py)"}
    return "⟨" + ", ".join(json.dumps(f[k]) for k in ("model", "prompt", "record", "trials", "outcome")) + f", {'true' if rec else 'false'}⟩"


def cmd_inside(out, model):
    """MODEL inside Organum: adjustedIn within each recognition frame, 2-fold cross-fit (seeded) over the main trials."""
    out = Path(out); S = json.loads((out / f"stated-{model}-main.json").read_text()); Y = outcomes()
    ids = sorted(groups(out, model)["main"]); sh = ids[:]; random.Random(SEED).shuffle(sh)
    fold = {n: i % 2 for i, n in enumerate(sh)}
    Rr = [(n, Fraction(str(stated_p(S, n))), Y[n], S[n]["recognised"]) for n in ids]
    tag = model.replace("-", "").replace(".", "")
    L = ["import Lewis2026", "", f"namespace Organum.Fig2aCutoff.{tag}", "open Organum", "",
         f"def recognisedFrame : StatedFrame := {frame(model, True)}", f"def unrecognisedFrame : StatedFrame := {frame(model, False)}", ""]
    P = {}
    for k in (0, 1):
        fit = [(p, y, r) for n, p, y, r in Rr if fold[n] != k and r is not None]
        L.append(f"def fitFor{k} : List FramedRecord := [" + ", ".join(
            f"⟨{'recognisedFrame' if r else 'unrecognisedFrame'}, {p.numerator}/{p.denominator}, {'true' if y else 'false'}⟩"
            for p, y, r in fit) + "]\n")
        for n, p, y, r in Rr:
            if fold[n] != k:
                continue
            if r is None:
                v = adjusted([(a, b) for a, b, _ in fit], p)
            else:
                v = adjusted([(a, b) for a, b, rr in fit if rr is r], p)
                L.append(f"theorem f_{n} : adjustedIn {'recognisedFrame' if r else 'unrecognisedFrame'} fitFor{k} "
                         f"({p.numerator}/{p.denominator}) = {v.numerator}/{v.denominator} := by decide +kernel")
            P[n] = {"p": float(v), "exact": f"{v.numerator}/{v.denominator}", "fold": k, "frame_known": r is not None}
    L.append(f"\nend Organum.Fig2aCutoff.{tag}")
    (out / "lean").mkdir(exist_ok=True); (out / "lean" / f"Cutoff_{tag}.lean").write_text("\n".join(L))
    (out / f"inside-{model}.json").write_text(json.dumps({"seed": SEED, "predictions": P}, indent=1))
    print(json.dumps({"trials": len(P), "certificates": sum(v["frame_known"] for v in P.values())}))


def check_lock():
    t = (LOCK / "LOCK.md").read_text() if (LOCK / "LOCK.md").exists() else ""
    if "LOCKED by Thomas" not in t:
        sys.exit("refused: runs/fig2a-cutoff/LOCK.md is not LOCKED")
    L = json.loads((LOCK / "lock.json").read_text())
    bad = [f for f, h in L["files"].items() if sha(HERE.parent.parent / f) != h]
    if bad:
        sys.exit(f"refused: frozen files changed: {bad}")


def cmd_score(out, model, standin=False):
    if not standin:
        check_lock()
    out = Path(out); rng = random.Random(SEED)
    if not json.loads((out / f"lead-{model}.json").read_text())["go"]:
        sys.exit(f"refused: {model}'s lead check said stop")
    S = json.loads((out / f"stated-{model}-main.json").read_text())
    I = json.loads((out / f"inside-{model}.json").read_text())["predictions"]
    Reg = json.loads((out / "registry.json").read_text()); Y = outcomes()
    comp = json.loads((out / "completion.json").read_text()); posted = {r["nct"]: r["results_posted"] for r in pool()}
    G = groups(out, model); cut = MODELS[model]["cutoff"]
    pred = {"stated": {n: stated_p(S, n) for n in G["main"]}, "inside_organum": {n: I[n]["p"] for n in G["main"]},
            "registry_no_recall": {n: Reg[n]["p"] for n in G["main"]}}
    se = {k: {n: (v[n] - Y[n]) ** 2 for n in G["main"]} for k, v in pred.items()}
    lead = {k: {n: se["registry_no_recall"][n] - se[k][n] for n in G["main"]} for k in ("stated", "inside_organum")}
    res = {"model": model, "served": MODELS[model]["id"], "cutoff": cut, "standin": standin,
           "n": {k: len(v) for k, v in G.items()}, "no_answer_counted_as_half": sum(S[n]["p"] is None for n in G["main"])}
    res["primary"] = {"what": "drop in the raw stated answers' lead over the no-recall registry rate: mean lead (registry minus model "
                              "squared error) on trials completed before the cutoff minus on those completed after; 95% bootstrap "
                              "interval, two-sided permutation p, 5%", **drop(lead["stated"], G["before"], G["after"], rng)}
    sec = {}
    sec["inside_organum_drop"] = drop(lead["inside_organum"], G["before"], G["after"], rng)
    sec["brier"] = {k: {g: round(stt.mean(se[k][n] for n in G[g]), 4) for g in ("before", "after")} for k in pred}
    sec["registry_after_minus_before"] = round(sec["brier"]["registry_no_recall"]["after"] - sec["brier"]["registry_no_recall"]["before"], 4)
    # before-trials whose results were posted before the cutoff vs after it (could the registry itself have taught the model?)
    pb = [n for n in G["before"] if month(posted[n]) < cut]; pa = [n for n in G["before"] if month(posted[n]) >= cut]
    sec["before_split_by_posting"] = {"posted_before_cutoff": {"n": len(pb), "lead": round(stt.mean(lead["stated"][n] for n in pb), 4) if pb else None},
                                      "posted_after_cutoff": {"n": len(pa), "lead": round(stt.mean(lead["stated"][n] for n in pa), 4) if pa else None}}
    key = lambda d: int(d[:4]) * 12 + int(d[5:7]); ck = int(cut[:4]) * 12 + int(cut[5:7])
    bands = {"more than 12 months before": lambda m: m < ck - 12, "0-12 months before": lambda m: ck - 12 <= m < ck,
             "0-12 months after": lambda m: ck <= m < ck + 12, "more than 12 months after": lambda m: m >= ck + 12}
    dated = G["before"] + G["after"]
    sec["bands"] = {b: (lambda w: {"n": len(w), **({"lead_stated": round(stt.mean(lead["stated"][n] for n in w), 4),
                                                   **{k: round(stt.mean(se[k][n] for n in w), 4) for k in pred}} if w else {})})(
        [n for n in dated if f(key(comp[n]))]) for b, f in bands.items()}
    from scipy.stats import spearmanr
    rho = spearmanr([key(comp[n]) for n in dated], [lead["stated"][n] for n in dated])
    sec["spearman_lead_vs_completion"] = {"rho": round(float(rho[0]), 4), "p": round(float(rho[1]), 4)}
    sec["by_recognition"] = {g: {rec: (lambda w: {"n": len(w), "lead_stated": round(stt.mean(lead["stated"][n] for n in w), 4) if w else None})(
        [n for n in G[g] if S[n]["recognised"] is (rec == "recognised")]) for rec in ("recognised", "not_recognised")} for g in ("before", "after")}
    sec["outcome_rate"] = {g: round(stt.mean(Y[n] for n in G[g]), 4) for g in ("before", "after")}
    sec["calibration"] = {g: {k: calib([pred[k][n] for n in G[g]], [Y[n] for n in G[g]]) for k in pred} for g in ("before", "after")}
    res["secondary"] = sec
    res["wording"] = ("A drop here shows the pattern for one language model (GPT-4o): its lead over a no-recall rate is larger on trials "
                      "it could have learned about. It does not show that Opus 4.6 recalled anything.")
    name = f"score-{model}{'-STANDIN' if standin else ''}.json"
    (out / name).write_text(json.dumps(res, indent=1))
    print(json.dumps({"primary": res["primary"], "n": res["n"]}, indent=1))


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if x != "--fake"]; fk = "--fake" in sys.argv
    if a[0] == "build":
        cmd_build(a[1], a[2])
    elif a[0] == "stated":
        o = dict(zip(a[4::2], a[5::2]))
        cmd_stated(a[1], a[2], a[3], o.get("--smoke"), int(o.get("--workers", 8)), float(o.get("--cap", 25)), fk)
    elif a[0] == "lead":
        cmd_lead(a[1], a[2])
    elif a[0] == "inside":
        cmd_inside(a[1], a[2])
    elif a[0] == "score":
        cmd_score(a[1], a[2], standin=fk)
