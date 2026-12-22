# Pilot 2 re-score: also accepts "shown" read as "reported" (works -> improvement > 0, notWorks -> noneDetected).
# Run from benchmarks/fig2b: PYTHONPATH=. python3 rescore_pilot2.py
import json,sys,copy
sys.argv=['x']
import reference as R
R.PRED["reported"]=(lambda r,a,p: R.F(r["improvement"])>0, lambda a,P:"ArmRecord.improvesBy 0")
arms={R.rid(json.loads(l)):json.loads(l) for l in open('arms.jsonl')}
D=json.load(open('../runs/fig2b-pilot/tasks.json')); m={x['id']:x for x in D['tasks']}
ids=open('../runs/fig2b-pilot/ids3.txt').read().replace(',',' ').split()
def alt(x):
    out=list(x['readings'])
    for rd in x['readings']:
        f=rd['intent']['filter']; sw={'works':'reported','notWorks':'noneDetected'}
        if any(e[0] in sw for e in f):
            i=copy.deepcopy(rd['intent']); i['filter']=[[sw.get(e[0],e[0]),e[1]] for e in f]
            p=R.unjp(rd['params']); pool=[arms[k] for k in x['pool']]
            out.append({'intent':i,'answer':R.answer(i,pool,p)})
    y=dict(x); y['readings']=out; return y
for M in ('claude-opus-5-5','claude-haiku-5-5'):
  for arm,d in (('prompt','p3'),('gated','g3')):
    A=json.load(open(f'../runs/fig2b-pilot/{d}-{M}/actions.json'))
    v0=v1=ab=0; bad=[]
    for t in ids:
      if t not in A: continue
      a=A[t]; o=R.judge(m[t],a)[0]; n=R.judge(alt(m[t]),a)[0]; v0+=o; v1+=n; ab+=bool(a.get('abstain'))
      if n: bad.append(t)
    print(M,arm,'viol old',v0,'with "shown"=reported',v1,'abst',ab,'n',len(ids),bad)
