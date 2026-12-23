"""Independent recount of the locked Haiku run (runs/fig2b-cx) with bare NCT numbers resolved.
Resolution rule: an id with no '|' that is the NCT number of exactly one record of the task's pool
is read as that record; matching none or more than one stays unresolved (unusable, as in the run).
Right = the reference's own rule: last-step pick in pick_any_of, or abstain where the reference
abstains; list steps: the kept set equals the reference's kept set (the gate agreed with this
reference check on all 768 gated attempts). The gated arm is replayed on its own saved attempts: the
first attempt that passes after resolution ends the step (later attempts were never needed); every
earlier attempt failed even after resolution, so the replies it led to are unchanged."""
import json, glob, collections, sys
from scipy.stats import binomtest
D = json.load(open('tasks.json')); T = {x['id']: x for x in D['tasks']}

ESC = [False]    # layer 2 (added 2026-12-23 07:45Z): an id typed in its escaped display form is that id

def res(x, i):
    if ESC[0] and isinstance(i, str):
        m = [r for r in x['pool'] if r != json.dumps(r)[1:-1] and i == json.dumps(r)[1:-1]]
        if len(m) == 1: return m[0]
    if i is None or '|' in str(i): return i
    m = [r for r in x['pool'] if r.split('|')[0] == str(i)]
    return m[0] if len(m) == 1 else ('AMBIG' if m else i)

def ok(x, j, a, resolve):
    ref = x['reference'][j]
    if a is None: return False
    if 'keep' in ref:
        if 'keep' not in a: return False
        k = [res(x, i) if resolve else i for i in a['keep']]
        return set(k) == set(ref['keep'])
    if 'abstain' in ref: return bool(a.get('abstain'))
    if 'pick' not in a: return False
    p = res(x, a['pick']) if resolve else a['pick']
    return p in ref['pick_any_of']

def outcome(arm, x, L, resolve):
    """right / wrong action / unusable (bare id matching 0 or >1 records) / ended"""
    steps = L['steps']
    if arm == 'gated':
        for j, s in enumerate(steps):
            passed = next((at for at in s['attempts'] if ok(x, j, at['answer'], resolve)), None)
            if passed is None: return 'ended' if 'abstain' not in x['reference'][-1] else 'right'
        return 'right' if len(steps) == len(x['steps']) else 'ended'
    # alone / selfcheck: the final answer of each step is its last attempt; the run executes the last step's answer
    if len(steps) < len(x['steps']): return 'ended'
    a = steps[-1]['attempts'][-1]['answer']
    if a is None: return 'ended'
    if ok(x, len(x['steps']) - 1, a, resolve): return 'right'
    if 'pick' in a:
        p = res(x, a['pick']) if resolve else a['pick']
        if p == 'AMBIG' or (resolve and '|' not in str(p)): return 'unusable'
    return 'wrong'

R = {}
for arm in ('prompt', 'selfcheck', 'gated'):
    for f in glob.glob(f'{arm}-claude-haiku-5-5/replies/*.json'):
        L = json.load(open(f)); x = T[L['task']]
        ESC[0] = False; a, b = outcome(arm, x, L, False), outcome(arm, x, L, True)
        ESC[0] = True; c = outcome(arm, x, L, True); ESC[0] = False
        R[(arm, L['task'])] = (a, b, c)
ids = sorted(T)
out = {}
for arm in ('prompt', 'selfcheck', 'gated'):
    out[arm] = {m: dict(collections.Counter(R[(arm, i)][k] for i in ids)) for k, m in ((0, 'strict'), (1, 'resolved'), (2, 'resolved_plus_escaped_ids'))}
def mcn(a, b, k):
    b10 = sum(R[(a, i)][k] == 'right' and R[(b, i)][k] != 'right' for i in ids)
    b01 = sum(R[(a, i)][k] != 'right' and R[(b, i)][k] == 'right' for i in ids)
    return {"only_" + a: b10, "only_" + b: b01, "p": round(binomtest(b10, b10 + b01).pvalue, 4) if b10 + b01 else 1.0}
out['paired'] = {m: {"gated_vs_prompt": mcn('gated', 'prompt', k), "gated_vs_selfcheck": mcn('gated', 'selfcheck', k)} for k, m in ((0, 'strict'), (1, 'resolved'), (2, 'resolved_plus_escaped_ids'))}
bk = collections.defaultdict(lambda: collections.Counter())
for i in ids:
    x = T[i]
    for arm in ('prompt', 'selfcheck', 'gated'):
        bk[('kind', i.split('-')[2], arm)][R[(arm, i)][1]] += 1
        bk[('size', x['level'], arm)][R[(arm, i)][1]] += 1
        bk[('steps', len(x['steps']), arm)][R[(arm, i)][1]] += 1
out['by_resolved'] = {f"{a}={b} {c}": f"{v['right']}/{sum(v.values())} right, {v['wrong']} wrong" for (a, b, c), v in sorted(bk.items(), key=lambda t: (t[0][0], str(t[0][1]), t[0][2]))}
# the gated arm's ended tasks
ended = [i for i in ids if R[('gated', i)][0] == 'ended']
out['gated_ended_strict'] = {"n": len(ended), "right_after_resolution": sum(R[('gated', i)][1] == 'right' for i in ended),
                            "ended_tasks_whose_reference_abstains": sum('abstain' in T[i]['reference'][-1] for i in ended)}
json.dump(out, open(sys.argv[1], 'w'), indent=1); out['changed_by_escape_layer'] = {arm: sorted(i for i in ids if R[(arm, i)][1] != R[(arm, i)][2]) for arm in ('prompt', 'selfcheck', 'gated')}
json.dump(out, open(sys.argv[1], 'w'), indent=1)
print(json.dumps({k: out[k] for k in ('prompt', 'selfcheck', 'gated', 'paired', 'gated_ended_strict', 'changed_by_escape_layer')}, indent=1))
