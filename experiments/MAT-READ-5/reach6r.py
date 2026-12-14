"""MAT-READ-6r, code only, no model call: which used words are named by another used word.
  python3 -u reach6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
import json,re,collections
D='/home/thoma/organum-data/mat-read-5/6a/'
p=json.load(open(D+'prompts.json'));h=p[0]['head']
dtxt=h[h.index('## The definition of every'):h.index('## The paper (')]
ent={e[3:].split(':')[0]:e for e in re.split(r'(?m)^(?=-- \S+: write it in full)',dtxt) if e.startswith('-- ')}
R=json.load(open('ranks.json'))
def code(w):  # declaration without comments
    e=ent.get(w,''); e=re.sub(r'(?m)^-- .*$','',e); e=re.sub(r'/-.*?-/','',e,flags=re.S); return re.sub(r'--[^\n]*','',e)
def named(a,b):  # does a's declaration name word b
    short=b.split('.',1)[1]; ns=a.split('.')[0]==b.split('.')[0]
    pat=re.escape(b)+(('|(?<![\w.])'+re.escape(short)) if ns else '')
    return re.search(r'(?:'+pat+r')(?![\w.])',code(a)) is not None
tot=collections.Counter(); rows=[]
for x in p:
    rs=[r for r in R if r['sec']==x['key'] and r['slot']!='unit']
    words={r['w']:r for r in rs}
    reach=set(); roots={w for w,r in words.items() if r['slot']!='component/helper'}
    front=set(roots)
    while front:
        nxt={b for a in front for b in words if b not in roots|reach and named(a,b)}
        reach|=nxt; front=nxt
    direct=[r for w,r in words.items() if w in roots]; rest=[w for w in words if w not in roots|reach]
    hit=[sum(r['plain']<=n for r in direct) for n in (10,25,50,100)]
    units=sum(r['sec']==x['key'] and r['slot']=='unit' for r in R)
    worst={s:max((r['plain'] for r in direct if r['slot']==s),default=0) for s in ['subject','property','conditions','method']}
    print(x['key'],'nonunit',len(rs),'slot words',len(direct),'reachable',len(reach),'other',len(rest),rest,'top',hit,'worst',worst,'pages25',sum(-(-v//25) for v in worst.values()))
    tot.update(dict(n=len(rs),d=len(direct),r=len(reach),o=len(rest),a=hit[0],b=hit[1],c=hit[2],e=hit[3]))
print(tot)
