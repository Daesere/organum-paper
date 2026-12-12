"""MAT-READ-3g: lookup before define, on 3e's saved stage 1-2 of 2104.10991 (r1, r2), each read on its own copy of the pre-3e layer.
  ORG_ROUTE=sub python3 -u run3g.py dry   no model call: missing words and slot-check uses per read, projected cost
  ORG_ROUTE=sub python3 -u run3g.py run   per read: one Haiku lookup per missing word (pick a library word of that slot, or NEW),
                                          slot check, definition pass for NEW and slot-failed words, stages 4-6, ledger
  ORG_ROUTE=sub python3 -u run3g.py shared[-dry]   one definition pass over both reads (the picks of `run` reused); only the numbers
                                          with a missing word are rerun, every other number keeps 3e's result. Outputs in 3g-shared.
  ORG_ROUTE=sub ORG3D_D=~/organum-data/mat-read-3/3j python3 -u run3g.py 3j[-dry]   `shared` with the 3j definer; outputs in ORG3D_D.
Outputs in ~/organum-data/mat-read-3/3g (ORG3G_D)."""
import collections
import copy
import json
import math
import os
import re
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
os.environ.setdefault("ORG_ROUTE", "sub")
sys.path.insert(0, str(HERE))
import run3d  # noqa: E402  (also puts the harness on sys.path)
from organum_harness import libindex, llm, staged, staged_3c, staged_new  # noqa: E402
from organum_harness.llm import HAIKU  # noqa: E402

assert run3d.ROUTE == "sub", "3g runs on the subscription route only"
E = run3d.D3 / "3e"
D = Path(os.environ["ORG3G_D"]) if os.environ.get("ORG3G_D") else run3d.D3 / "3g"
K = "2104.10991"
RUNS = ("r1", "r2")
NS = {"r1": "W3g1", "r2": "W3g2"}                  # separate namespaces: the two reads' new words are never the same name
CLASS = {"subject": "Subject", "property": "Property", "conditions": "Conditions", "method": "ObsMethod"}
TOP = 15
PER_LOOKUP, PER_CONCEPT, PER_ITEM = 0.0005, 0.02, 0.0028     # imputed $; 3e's stages 4-6 of this paper: $0.69 and $0.81 for ~250 live items

LOOKUP = """A reader of a materials paper needs a word of a typed vocabulary (Lean) for the {slot} of some observations, and has none yet.
Before a new word is defined, check whether one of the library words below already means the same thing and can be used for it.

The missing word: {name}
What it should mean: {desc}
Sentences and table rows that use it:
{sites}

Library words of the {slot} kind (name: description):
{words}

Pick a library word only if it means the same thing as the missing word, so that writing it in these observations is correct. A word
that is merely related, narrower or broader is not the same thing. Reply with one JSON object, nothing else:
{{"pick": "<full name of one word above>"}}   or   {{"pick": "NEW", "reason": "<why none of them means it>"}}"""


def instances(work) -> dict:
    """qualified type name -> set of slot classes (Organum.Subject, ...) it has an instance for, over the library and the layer."""
    have = collections.defaultdict(set)
    names = set(work.words())
    for m in work.modules():
        stack = []
        for line in work.text(m).splitlines():
            n = re.match(r"namespace\s+(\S+)", line)
            if n:
                stack.append(n.group(1))
            elif re.match(r"end\s+\S+", line) and stack:
                stack.pop()
            i = re.match(r"instance\b.*?:\s*Organum\.(Subject|Property|Conditions|ObsMethod)\s+\(?([\w.']+)", line)
            if i:
                ns = ".".join(stack)
                q = i.group(2)
                full = next((c for c in (f"{ns}.{q}" if ns else q, q) if c in names), q)
                have[full].add(i.group(1))
    words = work.words()
    short = collections.defaultdict(list)
    for q in words:
        short[q.split(".")[-1]].append(q)
    for q, d in words.items():                  # a constant (`def gapP : T := ...`) fills the slots its type T fills
        t = re.match(r":\s*([\w.']+)\s*$", d["sig"])
        if d["kind"] in ("def", "abbrev") and t:
            x = t.group(1)
            x = x if x in words else (short[x][0] if len(short[x]) == 1 else x)
            if x in have:
                have[q] = set(have[q]) | have[x]
    return have


def load_saved(r, prev):
    """3e's stage 2 for this read, with the words 3e's definition pass put in place turned back into the missing words ("@pid")."""
    old = {it["id"]: it for it in prev["items"]}
    n = 0
    for it in r.items:
        o = old.get(it["id"])
        if it["kind"] != "data" or it["status"] is not None or not o or "s2" not in o:
            continue
        n += 1
        for k in ("s2", "what", "condition_of", "qualified_by", "unit_word"):
            if k in o:
                it[k] = copy.deepcopy(o[k])
        notes = " ".join(o.get("notes") or [])
        if o["status"] == "out of scope" and ("not a value" in notes or "condition of" in notes):
            it["status"], it["notes"] = "out of scope", list(o["notes"])
    r.word_proposals = copy.deepcopy(prev.get("word_proposals") or {})
    r.unit_proposals = copy.deepcopy(prev.get("unit_proposals") or {})
    words = json.loads((E / "words.json").read_text())["concepts"]
    units = json.loads((E / "units.json").read_text())["concepts"]
    qword = {pid: c["qname"] for c in words if c.get("ok") for pid in c["members"]}
    qunit = {pid: c["qname"] for c in units if c.get("ok") for pid in c["members"]}
    by = {it["id"]: it for it in r.items}
    for pid, p in r.word_proposals.items():                # the slot the proposal was needed in first, then any other slot holding it
        for iid in p["sites"]:
            w = ((by.get(iid) or {}).get("s2") or {}).get("words") or {}
            if f"@{pid}" in w.values():
                continue
            slots = [s for s, x in w.items() if x == qword.get(pid)]
            if slots:
                w[p["slot"] if p["slot"] in slots else slots[0]] = f"@{pid}"
    for pid, p in r.unit_proposals.items():
        for iid in p["sites"]:
            it = by.get(iid)
            if it is not None and it.get("unit_word") in (qunit.get(pid), f"@{pid}"):
                it["unit_word"] = f"@{pid}"
    left = sorted({x for it in r.items for x in (((it.get("s2") or {}).get("words") or {}).values()) if isinstance(x, str) and x.startswith("W3n.")})
    left += sorted({it["unit_word"] for it in r.items if str(it.get("unit_word")).startswith("W3n.")})
    assert not left, f"{r.run}: 3e words still in the read: {left[:8]}"
    r.log["s2_reused"] = n


def live(r):
    return [it for it in r.items if it["kind"] == "data" and it["status"] is None]


def slot_bad(r, have):
    """(word, slot) -> item ids, for words used in a slot they have no instance for (words with no instance at all included)."""
    bad = collections.defaultdict(list)
    for it in r.items:
        w = (it.get("s2") or {}).get("words") or {}
        if it["status"] is not None or it.get("condition_of"):
            continue
        for slot, x in w.items():
            if slot in CLASS and isinstance(x, str) and x != "PUnit" and not x.startswith("@") and CLASS[slot] not in have.get(x, set()):
                bad[(x, slot)].append(it["id"])
    return bad


def setup(runs):
    D.mkdir(parents=True, exist_ok=True)
    out = {}
    for run_ in runs:
        run3d.D = D / run_
        run3d.D.mkdir(parents=True, exist_ok=True)
        L, known = run3d.layer()                            # 3b's frozen layer, 3c's unit words and pass-2 words; nothing of 3e
        r = run3d.make_readers(None, L, known, [K], [run_])[(run_, K)]
        load_saved(r, json.loads((E / f"read_{run_}" / f"{K}.json").read_text()))
        run3d.adopt_all(r, L)
        out[run_] = (r, L, known)
    return out


def sites_of(r, props, items_by):
    def f(pid):
        p = props[pid]
        out = []
        for iid in p["sites"]:
            it = items_by[iid]
            libw = [w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and w != "PUnit" and not w.startswith("@")]
            out.append((p["paper"], iid, it["quote"], it["what"], libw))
        return out
    return f


AVOGADRO = 6.02214076e23
PER_ENTITY = re.compile(r"\s*(?:(?:/|\bper\b)\s*(?:atom|at\.?|f\.\s?u\.?|fu|formula[ -]unit)"
                        r"|[\s·*]\s*(?:atom|f\.u\.)\s*(?:\^?\s*[-−]1|⁻¹))\s*$")      # per atom or formula unit, one entity either way
BOHR = re.compile(r"(?:[μµu]_?B|mu_B)$")


def unit_si(symbol):
    """(plain, per mole): the (SI dimension, factor) readings of a written unit symbol, or None when it cannot be read. `plain` leaves
    any "per atom" out; `per mole` is set for a symbol per atom or formula unit, and for μB (a moment per formula unit), else None."""
    s = (symbol or "").strip().strip("()[]")
    bare = PER_ENTITY.sub("", s).strip()
    per = bare != s
    if BOHR.match(bare):
        bare, per = "bohr_magneton", True
    x = staged_3c.to_pint(bare)
    if not x:
        return None
    try:
        dims, factor = staged_3c.pint_si(x)
    except Exception:
        return None
    plain = (dims, float(factor))
    return plain, ({**dims, "amount": dims.get("amount", 0) - 1}, float(factor) * AVOGADRO) if per else None


def check_unit_pick(rec, p, known):
    """A picked unit word whose dimension or scale differs from the missing symbol's is treated as NEW (a fact pint checks). A symbol
    per atom (or μB) must pick a word per mole, or a word that lists that very symbol and counts the atom as no unit."""
    if rec["pick"] == "NEW":
        return rec
    symbol = p.get("symbol")
    read = unit_si(symbol)
    if read is None:
        rec["dim_check"] = f"not checked: pint cannot read the symbol {symbol!r}"
        return rec
    plain, mole = read
    word = known[rec["pick"]]
    have = {k: v for k, v in word["dim"].items() if v}
    scale = float(f"{word['mant']}e{word['exp']}")
    mu = lambda t: t.strip().replace("µ", "μ")
    listed = mu(symbol) in [mu(x) for x in word.get("symbols", [])]
    wants = [plain] if mole is None else [mole] + ([plain] if listed else [])
    if any(d == have and math.isclose(f, scale, rel_tol=1e-6) for d, f in wants):
        rec["dim_check"] = "ok"
        return rec
    dims, factor = wants[0]
    why = f"dimension {have}, the symbol {symbol!r} has {dims}" if dims != have else f"SI scale {scale:g}, the symbol {symbol!r} has {factor:g}"
    rec.update(rejected=rec["pick"], pick="NEW", reason=f"picked {rec['pick']} has {why}")
    return rec


def lookup(r, m, p, slot, pool, items_by):
    """One Haiku call: the library word picked for proposal p, or NEW. `pool`: qualified name -> docstring."""
    q = p["name"] + " " + str(p["description"])
    top = sorted(pool, key=lambda w: (-staged.similar(q, w.split(".")[-1] + " " + pool[w]), w))[:TOP]
    sites = "\n".join(f"- \"{items_by[i]['quote'][:300]}\" -- {items_by[i]['what']}" for i in p["sites"][:6])
    words = "\n".join(f"- {w}: {' '.join(pool[w].split())[:400] or '(no description)'}" for w in top)
    ans = m.json("s3l", HAIKU, LOOKUP.format(slot=slot, name=p["name"], desc=str(p["description"])[:600], sites=sites, words=words))
    ans = ans if isinstance(ans, dict) else {}
    pick = ans.get("pick")
    rec = {"pid": p["pid"], "name": p["name"], "slot": slot, "sites": len(p["sites"]), "shortlist": top}
    if pick in top:
        rec.update(pick=pick)
    else:
        rec.update(pick="NEW", reason=str(ans.get("reason") or (f"answered {pick!r}, not in the shortlist" if pick else "no usable reply")))
    print("LOOKUP", r.run, slot, p["name"], "->", rec["pick"], rec.get("reason", "")[:150], flush=True)
    return rec


def word_step(r, L, known, m):
    """Lookup, slot check, definition pass (and one more for a defined word that fails the slot check). -> the log."""
    items_by = {it["id"]: it for it in r.items}
    words = r.work.words()
    have = instances(r.work)
    log = {"lookups": [], "slot_checks": [], "definitions": []}
    wpick, upick = {}, {}
    for pid, p in r.word_proposals.items():
        pool = {q: d["doc"] for q, d in words.items() if d["kind"] != "def" and CLASS[p["slot"]] in have.get(q, set())}
        rec = lookup(r, m, p, p["slot"], pool, items_by)
        log["lookups"].append(rec)
        if rec["pick"] != "NEW":
            wpick[pid] = rec["pick"]
    for pid, p in r.unit_proposals.items():
        pool = {q: (words.get(q) or {}).get("doc") or ", ".join(d["symbols"]) for q, d in known.items()}
        pool = {q: f"{doc} [symbols: {', '.join(known[q]['symbols'])}]" for q, doc in pool.items()}
        rec = check_unit_pick(lookup(r, m, p, "unit", pool, items_by), p, known)
        log["lookups"].append(rec)
        if rec["pick"] != "NEW":
            upick[pid] = rec["pick"]
    for it in r.items:
        w = (it.get("s2") or {}).get("words") or {}
        for s, x in list(w.items()):
            if isinstance(x, str) and x.startswith("@") and x[1:] in wpick:
                w[s] = wpick[x[1:]]
    r.apply_units({pid: upick.get(pid) or f"@{pid}" for pid in r.unit_proposals})
    for it in r.items:                                      # apply_units strips one "@": restore it on the NEW ones
        u = it.get("unit_word")
        if isinstance(u, str) and "|u:" in u and not u.startswith("@"):
            it["unit_word"] = "@" + u

    ns = NS[r.run]
    new_u = [p for pid, p in r.unit_proposals.items() if pid not in upick]
    ulog = staged_3c.define_units(new_u, lambda pid: [(a, b, c, d) for a, b, c, d, _ in sites_of(r, r.unit_proposals, items_by)(pid)], m, L, ns,
                                  {q.split(".")[-1] for q in L.words()}) if new_u else {"proposals": 0, "concepts": []}
    log["units"] = ulog
    units = json.loads((run3d.C / "units.json").read_text())["concepts"]
    units_new = json.loads((run3d.C / "units_new.json").read_text())["concepts"] if (run3d.C / "units_new.json").exists() else []
    r.known = staged_3c.known_units([{"concepts": units + units_new + ulog["concepts"]}])
    r.apply_units({pid: c["qname"] for c in ulog["concepts"] if c.get("ok") for pid in c["members"]})

    props = {pid: p for pid, p in r.word_proposals.items() if pid not in wpick}
    core = r.core_text()
    origin = {w: "lookup" for w in wpick.values()}
    for rnd, lns in enumerate((ns, ns + "s")):
        run3d.adopt_all(r, L)
        have = instances(r.work)
        words = r.work.words()
        for (w, slot), sites in slot_bad(r, have).items():          # send back to the definition pass with the slot named
            pid = f"{K}/{r.run}|{w.split('.')[-1]}As{slot.title()}{'' if rnd == 0 else rnd}"
            has = ", ".join(sorted(have.get(w, set()))) or "none"
            props[pid] = {"pid": pid, "paper": f"{K}/{r.run}", "name": f"{w.split('.')[-1]}As{slot.title()}", "slot": slot, "depends_on": [], "sites": sites,
                          "description": f"A word that fills the {slot} slot (instance Organum.{CLASS[slot]}) is needed. The existing word {w} "
                                         f"(instances: {has}; \"{' '.join((words.get(w) or {}).get('doc', '').split())[:300]}\") cannot fill it."}
            log["slot_checks"].append({"round": rnd, "word": w, "slot": slot, "has": has, "sites": len(sites),
                                       "came_from": origin.get(w, "definition" if w.startswith(ns) else "stage 2")})
            for iid in sites:
                items_by[iid]["s2"]["words"][slot] = "@" + pid
        todo = {pid: p for pid, p in props.items() if any(f"@{pid}" in ((items_by[i].get("s2") or {}).get("words") or {}).values() for i in p["sites"])}
        if not todo:
            break
        wlog = staged_new.group_and_define(list(todo.values()), sites_of(r, todo, items_by), m, L, lns, core, state=D / r.run / f"words_state_{rnd}.json")
        wlog["probe_ok"], wlog["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
        log["definitions"].append(wlog)
        if not wlog["probe_ok"]:
            sys.exit("PROBE FAILED after the definition pass: " + wlog["probe_out"][:600])
        origin.update({c["qname"]: "definition" for c in wlog["concepts"] if c["ok"]})
        run3d.adopt_all(r, L)
        r.apply_words({pid: (c["qname"] if c["ok"] else None) for c in wlog["concepts"] for pid in c["members"]})
    run3d.adopt_all(r, L)
    r.reject_dimless()
    left = slot_bad(r, instances(r.work))
    log["slot_still_bad"] = [{"word": w, "slot": s, "sites": len(x)} for (w, s), x in left.items()]
    return log


def finish(run_, r, log, m):
    r.stage4(); r.stage5(); r.stage6(); r.ledger()
    res = r.result()
    res["lookup"] = log
    res["word_step_cost_usd"] = m.cost()
    res["word_step_tokens"] = m.snapshot()
    (D / f"read_{run_}").mkdir(parents=True, exist_ok=True)
    (D / f"read_{run_}" / f"{K}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    led = r.log["ledger"]
    print("done", run_, K, "numbers", led["numbers"], led["numbers_by_status"], f"read ${r.m.cost():.3f} word step ${m.cost():.3f}", flush=True)


def touched_items(r, prev):
    """Numbers whose stage 4-6 inputs the lookup can change: a missing word or unit, a condition of such a number, or a 3e record
    that wrote one of 3e's new words. Every other number keeps 3e's result."""
    t = set()
    recs = {x["item"]: x for x in prev["records"]}
    for it in r.items:
        if it["kind"] != "data" or it.get("condition_of"):
            continue
        w = ((it.get("s2") or {}).get("words") or {}).values()
        missing = it["status"] is None and (any(str(x).startswith("@") for x in w) or str(it.get("unit_word")).startswith("@"))
        if missing or "W3n." in json.dumps(recs.get(it["id"], {}), ensure_ascii=False):
            t.add(it["id"])
    return t | {it["id"] for it in r.items if it.get("condition_of") in t}


def shared(cmd, out=None, ns="W3gS"):
    """One definition pass over both reads (as 3e), with the lookup first; lookups are the ones run3g.py already made (same inputs).
    MAT-READ-3j passes its own `out` and namespace; a grouping already in out/words_state_0.json is used as it is."""
    out = out or D.parent / (D.name + "-shared")
    out.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(out / "sub_command.log")
    run3d.D = out
    L, known = run3d.layer()
    readers = run3d.make_readers(None, L, known, [K], list(RUNS))
    st = {r_: readers[(r_, K)] for r_ in RUNS}
    prevs, touched, props, uprops, items_by, origin = {}, {}, {}, {}, {}, {}
    for r_, r in st.items():
        prevs[r_] = json.loads((E / f"read_{r_}" / f"{K}.json").read_text())
        load_saved(r, prevs[r_])
        run3d.adopt_all(r, L)
        touched[r_] = touched_items(r, prevs[r_])
        items_by[r_] = {it["id"]: it for it in r.items}
    lookups = {}
    for r_, r in st.items():
        saved = {x["pid"]: x for x in json.loads((D / r_ / "lookup.json").read_text())["lookups"]}
        assert set(saved) == set(r.word_proposals) | set(r.unit_proposals), f"{r_}: saved lookups do not match the missing words"
        for pid, p in r.unit_proposals.items():
            saved[pid] = check_unit_pick(dict(saved[pid]), p, known)
        lookups[r_] = list(saved.values())
        for it in r.items:
            w = (it.get("s2") or {}).get("words") or {}
            for slot, x in list(w.items()):
                if isinstance(x, str) and x.startswith("@") and saved[x[1:]]["pick"] != "NEW":
                    w[slot] = saved[x[1:]]["pick"]
                    origin[w[slot]] = "lookup"
            u = it.get("unit_word")
            if isinstance(u, str) and u.startswith("@") and saved[u[1:]]["pick"] != "NEW":
                it["unit_word"] = saved[u[1:]]["pick"]
        props.update({pid: p for pid, p in r.word_proposals.items() if saved[pid]["pick"] == "NEW"})
        uprops.update({pid: p for pid, p in r.unit_proposals.items() if saved[pid]["pick"] == "NEW"})
    for r_, r in st.items():
        n = sum(1 for i in touched[r_] if items_by[r_][i]["kind"] == "data")
        print(f"SHARED {r_}: {n} of {sum(1 for i in r.items if i['kind'] == 'data')} numbers rerun; rejected unit picks "
              f"{[(x['name'], x['rejected']) for x in lookups[r_] if x.get('rejected')]}", flush=True)
    n_new, n_live = len(props) + len(uprops), sum(1 for r_ in st for i in touched[r_] if items_by[r_][i]["status"] is None)
    print(f"SHARED missing words to define: {len(props)} words, {len(uprops)} units; live numbers to rerun {n_live}; "
          f"projected imputed ${n_new * PER_CONCEPT + n_live * PER_ITEM:.2f}", flush=True)
    if cmd.endswith("-dry"):
        return
    m = llm.LLM(None, route="sub")
    def sites(pid):
        p = (props.get(pid) or uprops.get(pid))
        return sites_of(st[p["paper"].split("/")[1]], {**props, **uprops}, items_by[p["paper"].split("/")[1]])(pid)
    log = {"slot_checks": [], "definitions": []}
    try:
        ulog = staged_3c.define_units(list(uprops.values()), lambda pid: [x[:4] for x in sites(pid)], m, L, ns,
                                      {q.split(".")[-1] for q in L.words()}) if uprops else {"proposals": 0, "concepts": []}
        log["units"] = ulog
        units = json.loads((run3d.C / "units.json").read_text())["concepts"]
        units_new = json.loads((run3d.C / "units_new.json").read_text())["concepts"] if (run3d.C / "units_new.json").exists() else []
        allknown = staged_3c.known_units([{"concepts": units + units_new + ulog["concepts"]}])
        ucmap = {pid: c["qname"] for c in ulog["concepts"] if c.get("ok") for pid in c["members"]}
        for r_, r in st.items():
            r.known = allknown
            r.apply_units(ucmap)
        core = st["r1"].core_text()
        for rnd, lns in enumerate((ns, ns + "s")):
            for r_, r in st.items():
                run3d.adopt_all(r, L)
            have = instances(st["r1"].work)
            words = st["r1"].work.words()
            for r_, r in st.items():
                for (w, slot), sts in slot_bad(r, have).items():
                    pid = f"{K}/{r_}|{w.split('.')[-1]}As{slot.title()}{'' if rnd == 0 else rnd}"
                    has = ", ".join(sorted(have.get(w, set()))) or "none"
                    props[pid] = {"pid": pid, "paper": f"{K}/{r_}", "name": f"{w.split('.')[-1]}As{slot.title()}", "slot": slot, "depends_on": [], "sites": sts,
                                  "description": f"A word that fills the {slot} slot (instance Organum.{CLASS[slot]}) is needed. The existing word {w} "
                                                 f"(instances: {has}; \"{' '.join((words.get(w) or {}).get('doc', '').split())[:300]}\") cannot fill it."}
                    log["slot_checks"].append({"read": r_, "round": rnd, "word": w, "slot": slot, "has": has, "sites": len(sts),
                                               "came_from": origin.get(w, "definition" if w.startswith(ns) else "stage 2")})
                    for iid in sts:
                        items_by[r_][iid]["s2"]["words"][slot] = "@" + pid
            todo = {pid: p for pid, p in props.items()
                    if any(f"@{pid}" in ((items_by[p["paper"].split("/")[1]][i].get("s2") or {}).get("words") or {}).values() for i in p["sites"])}
            if not todo:
                break
            wlog = staged_new.group_and_define(list(todo.values()), sites, m, L, lns, core, state=out / f"words_state_{rnd}.json")
            wlog["probe_ok"], wlog["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
            log["definitions"].append(wlog)
            if not wlog["probe_ok"]:
                sys.exit("PROBE FAILED after the definition pass: " + wlog["probe_out"][:600])
            origin.update({c["qname"]: "definition" for c in wlog["concepts"] if c["ok"]})
            for r_, r in st.items():
                run3d.adopt_all(r, L)
                r.apply_words({pid: (c["qname"] if c["ok"] else None) for c in wlog["concepts"] for pid in c["members"]})
        for r_, r in st.items():
            run3d.adopt_all(r, L)
            r.reject_dimless()
        log["slot_still_bad"] = [{"read": r_, "word": w, "slot": sl, "sites": len(x)} for r_, r in st.items() for (w, sl), x in slot_bad(r, instances(r.work)).items()]
        (out / "lookup.json").write_text(json.dumps({"lookups": lookups, **log}, indent=1, ensure_ascii=False) + "\n")

        def one(r_):
            r, prev = st[r_], prevs[r_]
            old = {it["id"]: it for it in prev["items"]}
            reused = {it["id"] for it in r.items if it["id"] not in touched[r_]}
            for it in r.items:
                if it["id"] in reused:
                    it["status"] = "reused"
            r.stage4(); r.stage6()
            for it in r.items:
                if it["id"] in reused:
                    theirs = copy.deepcopy(old[it["id"]])
                    it.clear(); it.update(theirs)
            r.ledger()
            res = r.result()
            res["records"] = res["records"] + [x for x in prev["records"] if x["item"] in reused]
            res["claims"] = prev["claims"]
            res["rerun_items"] = sorted(touched[r_])
            res["lookup"] = {"lookups": lookups[r_], "slot_checks": [x for x in log["slot_checks"] if x["read"] == r_],
                             "slot_still_bad": [x for x in log["slot_still_bad"] if x["read"] == r_], "definitions": log["definitions"]}
            res["word_step_cost_usd"] = m.cost()
            (out / f"read_{r_}").mkdir(parents=True, exist_ok=True)
            (out / f"read_{r_}" / f"{K}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
            led = r.log["ledger"]
            print("done", r_, K, "numbers", led["numbers"], led["numbers_by_status"], f"read ${r.m.cost():.3f}", flush=True)
        with ThreadPoolExecutor(2) as ex:
            list(ex.map(one, list(st)))
        print("phase reached: done; imputed", round(m.cost() + sum(r.m.cost() for r in st.values()), 3), flush=True)
    except llm.UsageLimit as e:
        (out / "STATUS.md").write_text(f"# MAT-READ-3g shared arm stopped at the usage limit\n\n{e}\n")
        print("USAGE LIMIT: stopped; see", out / "STATUS.md", flush=True)
    finally:
        shutil.rmtree(out / "work", ignore_errors=True)


def main(cmd):
    llm.SUB_LOG["path"] = str(D / "sub_command.log")
    st = setup(RUNS)
    total = 0.0
    for run_, (r, L, known) in st.items():
        bad = slot_bad(r, instances(r.work))
        nw, nu = len(r.word_proposals), len(r.unit_proposals)
        n = len(live(r))
        low = (nw + nu) * PER_LOOKUP + len(bad) * PER_CONCEPT + n * PER_ITEM
        high = low + (nw + nu) * PER_CONCEPT
        total += high
        print(f"MISSING {run_}: {nw} words {dict(collections.Counter(p['slot'] for p in r.word_proposals.values()))}, {nu} units; "
              f"stage-2 words failing the slot check: {[(w, s, len(x)) for (w, s), x in bad.items()]}; live numbers {n}; "
              f"projected imputed ${low:.2f} (every lookup picks) to ${high:.2f} (every lookup NEW)", flush=True)
    print(f"PROJECTED both reads, upper: ${total:.2f}", flush=True)
    if cmd != "run":
        return
    ms = {run_: llm.LLM(None, route="sub") for run_ in st}
    try:
        def one(run_):
            r, L, known = st[run_]
            log = word_step(r, L, known, ms[run_])
            (D / run_ / "lookup.json").write_text(json.dumps(log, indent=1, ensure_ascii=False) + "\n")
            finish(run_, r, log, ms[run_])
        with ThreadPoolExecutor(2) as ex:
            list(ex.map(one, list(st)))
        print("phase reached: done; imputed", round(sum(x.cost() for x in ms.values()) + sum(st[r][0].m.cost() for r in st), 3), flush=True)
    except llm.UsageLimit as e:
        (D / "STATUS.md").write_text(f"# MAT-READ-3g stopped at the usage limit\n\n{e}\n\nSaved: read_*/ for finished reads; {D}/r*/words_state_*.json.\n")
        print("USAGE LIMIT: stopped; see", D / "STATUS.md", flush=True)
    finally:
        for run_ in st:
            shutil.rmtree(D / run_ / "work", ignore_errors=True)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd in ("shared", "shared-dry"):
        shared(cmd)
    elif cmd in ("3j", "3j-dry"):                          # MAT-READ-3j: the same pass, the definer shown the nearest library words
        shared(cmd, out=Path(os.environ["ORG3D_D"]), ns="W3j")
    elif cmd in ("dry", "run"):
        main(cmd)
    else:
        sys.exit(__doc__)
