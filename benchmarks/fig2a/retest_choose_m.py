import json,sys,math
sys.path.insert(0,'.')
from dev_setups import shrink, WINDOWS
R=[json.loads(l) for l in open('rows.jsonl')]; R=[r for r in R if r['results_posted']<'2026-07-01']
chain=["phase","phase+condition","phase+cond+interv (locked)"]
for m in (2,5,10,20,35,50,75,100,200):
    out=[]
    for a,b in zip(WINDOWS[:5],WINDOWS[1:5]):  # choose on 2023-07..2025-06 only
        E=[r for r in R if r['results_posted']<a]; W=[r for r in R if a<=r['results_posted']<b]
        f=shrink(E,chain,m); out+=[(f(r)-r['excludes_null'])**2 for r in W]
    print(m, len(out), round(sum(out)/len(out),4))
