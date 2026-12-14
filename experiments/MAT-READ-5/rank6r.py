"""MAT-READ-6r, code only, no model call: rank of each used word under a token-overlap search.
  python3 -u rank6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
import json,re,collections,math,pickle
D='/home/thoma/organum-data/mat-read-5/6a/'
p=json.load(open(D+'prompts.json'));h=p[0]['head']
i=h.index('## The library index');j=h.index('## The definition of every')
idx={}
for l in h[i:j].split('\n'):
    if l.startswith('Reading.'):
        c=l.split(' | '); idx[c[1]]=dict(mod=c[0],kind=c[2],line=l,doc=' | '.join(c[4:]),cols=c)
units={l.split(' | ')[0]:l for l in h[h.index('## Unit words'):h.index("## The unit words'")].split('\n') if ' | ' in l}
deps=json.load(open('deps.json'));slots=json.load(open('slots.json'));recs=json.load(open(D+'records.json'))
STOP=set('the a an of in on at to for and or is are be was were by with as it its this that which from not no we our their there these those than then so such can has have been'.split())
def toks(s):
    s=re.sub(r'([a-z])([A-Z])',r'\1 \2',s)
    return {t for t in re.findall(r'[a-z]+',s.lower()) if len(t)>1 and t not in STOP}
def docpart(c):  # doc column without the trailing fields column
    d=c['cols'][4:]
    if len(d)>1 and re.match(r'(fields|constructors|no fields|no constructors)',d[-1]): d=d[:-1]
    return ' | '.join(d)
W={w:toks(w.split('.',1)[-1]+' '+docpart(c)) for w,c in idx.items()}
U={w:toks(w.split('.')[-1]+' '+l) for w,l in units.items()}
df=collections.Counter(t for s in W.values() for t in s)
idf={t:math.log(len(W)/n) for t,n in df.items()}
def word_of(c):
    parts=c.split('.')
    for e in range(len(parts),0,-1):
        q='.'.join(parts[:e])
        if q in idx or q in units: return q
def rank(q,pool,w,weighted):
    src=U if w in U else W
    sc={x:(sum(idf.get(t,0) for t in q&src[x]) if weighted else len(q&src[x])) for x in set(pool)|{w}}
    s=sc[w];gt=sum(v>s for v in sc.values());eq=sum(v==s for v in sc.values())-1
    return 1+gt+eq//2
def canon(t):
    t=t.split()[0].strip('()') if t else t
    return t
out=[]
for x in p:
    k=x['key'];d=deps[k]
    js=json.load(open(D+k+'.json'))
    def closure(n,seen):
        for c,m,kind in d.get(n,[]):
            if m=='LOCAL' and c in d and c not in seen: seen.add(c);closure(c,seen)
        return seen
    def ext(n):
        s=set()
        for y in closure(n,{n}):
            for c,m,kind in d.get(y,[]):
                if m.startswith('Reading.') and word_of(c): s.add(word_of(c))
        return s
    used={}
    for n,l in d.items():
        for c,m,kind in l:
            if m.startswith('Reading.'):
                w=word_of(c)
                if w: used.setdefault(w,{'uses':set()})['uses'].add((c,kind))
    quotes=collections.defaultdict(list)
    for o in js['observations']:
        r=str(o.get('record',''))
        full=[n for n in d if n==r or n.endswith('.'+r.split('.')[-1])]
        if full:
            for w in ext(full[0]): quotes[w].append(str(o.get('quote','')))
    slotuse=collections.defaultdict(set)
    for row in recs[k]:
        for key,name in zip('SPCM',['subject','property','conditions','method']):
            w=word_of(row[key].strip('()').split()[0])
            if w: slotuse[w].add(name)
    sec=toks(x['section'])
    for w,v in used.items():
        if w in units: slot='unit'
        elif slotuse[w]: slot=sorted(slotuse[w])[0]
        else: slot='component/helper'
        if slot=='unit': pool=list(units)
        elif slot=='component/helper': pool=[y for y in idx if y not in slots]
        else: pool=[y for y in idx if slot in slots.get(y,[])]
        qs=quotes[w] or ['']
        r={}
        for label,wt,usesec in [('plain',False,True),('idf',True,True),('quote',False,False)]:
            cand=[q for q in qs if q] or ['']
            Q=[(sec if usesec or not q else set())|toks(q) for q in set(cand)]
            r[label]=min(rank(q,pool,w,wt) for q in Q)
            r[label+'_all']=min(rank(q,list(units if w in units else idx),w,wt) for q in Q)
        tagged= w in units or slot=='component/helper' or slot in slots.get(w,[])
        nested=any(w.startswith(o+'.') for o in used if o!=w)
        out.append(dict(sec=k,w=w,slot=slot,pool=len(pool),tagged=tagged,nested=nested,uses=sorted(v['uses']),nq=len(quotes[w]),
            mod=idx[w]['mod'] if w in idx else 'units',**r))
json.dump(out,open('ranks.json','w'))
def tab(rows,label):
    return [sum(r[label]<=n for r in rows) for n in (10,25,50,100)]+[len(rows)]
print('pools',collections.Counter(s for w in idx for s in slots.get(w,[])),len([y for y in idx if y not in slots]),len(units))
for lab in ['plain','idf','quote','plain_all','idf_all','quote_all']:
    print(lab,'all',tab(out,lab))
    for s in ['subject','property','conditions','method','component/helper','unit']: print('   ',s,tab([r for r in out if r['slot']==s],lab))
    print('    nonnested nonunit',tab([r for r in out if not r['nested'] and r['slot']!='unit'],lab))
for x in p:
    rs=[r for r in out if r['sec']==x['key']]
    own=sum(r['mod'] in('Reading.P2104_10991','Reading.P2103_17110') for r in rs)
    print(x['key'],len(rs),'own',own,collections.Counter(r['slot'] for r in rs).most_common(),'plain',tab(rs,'plain'),'idf',tab(rs,'idf'),'worst',max(r['plain'] for r in rs))
seen={}
for r in out: seen.setdefault((r['w'],r['slot']),[]).append(r)
print('distinct words',len({r['w'] for r in out}),'distinct word-slot',len(seen))
for (w,s),rs in sorted(seen.items(),key=lambda a:(a[0][1],a[0][0])):
    print(s,w,'mod',rs[0]['mod'],'n',len(rs),'pool',rs[0]['pool'],'tag',rs[0]['tagged'],'plain',[r['plain'] for r in rs],'idf',[r['idf'] for r in rs])
