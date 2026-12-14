"""MAT-READ-6r, code only, no model call: what each used word needed beyond name and doc.
  python3 -u defs6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
HERE6R = Path(__file__).resolve().parent
exec(open(HERE6R / 'rank6r.py').read().split('out=[]')[0])
ranks=json.load(open('ranks.json'))
res={}
for r in ranks:
    w=r['w']
    if w in units:
        res.setdefault(w,{'cat':'unit','need':set()});continue
    c=idx[w]; fields=c['cols'][-1] if re.match(r'(fields|constructors|no fields|no constructors)',c['cols'][-1]) else ''
    need=set()
    for name,kind in r['uses']:
        if kind.startswith('ctor:'):
            _,ind,n=kind.split(':')
            if ind!=w: continue
            if name==w+'.mk':
                if int(n)>0: need.add('mk')
            else: need.add(name[len(w)+1:])
        elif kind.startswith('proj:') and name.startswith(w+'.'): need.add(name[len(w)+1:])
        elif kind=='def' and name.startswith(w+'.') and not name.split('.')[-1].startswith(('inst','match')): need.add(name[len(w)+1:])
    cur=res.setdefault(w,{'cat':'','need':set(),'fields':fields,'kind':c['kind'],'type':c['cols'][3]})
    cur['need']|={n for n in need if n not in ('rec','ctorIdx','_sizeOf_inst','recOn','casesOn','noConfusion')}
cnt=collections.defaultdict(list)
for w,v in res.items():
    if v['cat']=='unit': cnt['unit'].append(w);continue
    f=v['fields'];need=v['need']
    if v['kind'].startswith(('def','abbrev')): cat='def/abbrev: signature (index type column)'
    elif not need: cat='name+doc'
    elif 'mk' in need:
        cat='index member list cut at 200 chars' if f.endswith('…') or not f else 'index member list complete'
    else:
        shown=all(re.search(r'(?<![\w.])'+re.escape(n)+r'(?![\w])',f) for n in need)
        cat='index member list complete' if shown and not f.endswith('…') else ('used members shown, list cut' if shown else 'index member list cut at 200 chars')
    cnt[cat].append((w,sorted(need)))
    v['cat']=cat
for k,v in cnt.items(): print(k,len(v),v,'\n')
import statistics
for w in ['W3b.ExchangeEnhancementFactor.Locus','W3b.BandGapDataset','W3b.CarrierState','W3b.ExperimentalConditions','Jana2021.bulkS']:
    if w in idx: print(idx[w]['line'])
# per-section
for x in p:
    rs=[r for r in ranks if r['sec']==x['key']]
    print(x['key'],collections.Counter(res[r['w']]['cat'] for r in rs))
lines=[l for l in h[i:j].split('\n') if l.startswith('Reading.')]
print('avg index line chars',sum(map(len,lines))/len(lines))
for x in [p[1],p[-4]]:
    j_=json.load(open(D+'replies/'+x['key']+'.1.json'))
    u=j_['usage'];print(x['key'],(len(x['head'])+len(x['tail']))/(u['cache_creation_input_tokens']+u['cache_read_input_tokens']))
# definition sizes of used words
dstart=j; dtxt=h[j:h.index('## The paper (')]
ent={e[3:].split(':')[0]:e for e in re.split(r'(?m)^(?=-- \S+: write it in full)',dtxt) if e.startswith('-- ')}
for x in p:
    rs=[r for r in ranks if r['sec']==x['key'] and r['slot']!='unit']
    print(x['key'],'used-defs chars',sum(len(ent.get(r['w'],'')) for r in rs),'missing',[r['w'] for r in rs if r['w'] not in ent],'tail',len(x['tail']))
ud=h[h.index("## The unit words' definitions"):i];print('unit defs chars',len(ud))
