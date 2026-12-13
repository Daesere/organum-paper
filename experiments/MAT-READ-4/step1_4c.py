"""MAT-READ-4c step 1, code only: the block samples' method and conditions side by side on 4b's reads (2104.10991 r2 band-gap
table and 10 split blocks, seed 0), and how the disagreements divide. A block is split when its three samples differ on either."""
import json,random,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'harness'))
from organum_harness import staged_4b
D=Path.home()/'organum-data/mat-read-4/4b'
def vals(s,f): return frozenset(staged_4b.norm(x.get(f)) for x in s)
blocks={(k,r,b):v for k in ('2104.10991','2103.17110') for r in ('r1','r2') for b,v in json.load(open(D/f'read_{r}/{k}.before_judge.json'))['log']['block_votes'].items()}
split=sorted(key for key,v in blocks.items() if any(len({vals(s,f) for s in v['samples']})>1 for f in ('method','conditions')))
pick=random.Random(0).sample([x for x in split if x!=('2104.10991','r2','T3')],10)
print(len(split),'of',len(blocks),'split on method or conditions')
for key in [('2104.10991','r2','T3')]+pick:
    v=blocks[key]; print('=== ',*key)
    for i,s in enumerate(v['samples'],1):
        for x in s: print(f"  s{i} {x['block']}: method={x.get('method')!r} | conditions={x.get('conditions')!r}")
    for x in v['voted']: print(f"  voted {x['block']}: method={x.get('method')!r} | conditions={x.get('conditions')!r} | rows={x.get('rows')!r} cols={x.get('columns')!r}")

import re,collections
T=re.compile(r'mggac|scan|metagga|metaxc|dft|functional|measurement|magneto|optical|spectro|kohnsham|method|copy|xc\b',re.I)
conds=collections.Counter(); methods=collections.Counter(); kinds=collections.Counter()
for key,v in blocks.items():
    for s in v['samples']:
        for x in s:
            c=str(x.get('conditions')); conds[c]+=1
    mp=[vals(s,'method') for s in v['samples']]; cp=[vals(s,'conditions') for s in v['samples']]
    empty={'punit','none',''}
    for name,sets in (('method',mp),('conditions',cp)):
        if len(set(sets))>1:
            filled={frozenset(a-empty) for a in sets if a-empty}
            kinds[(name,'only filled vs empty' if len(filled)<=1 else 'two or more different words')]+=1
print(kinds)
print('technique-named conditions words:',{k:n for k,n in conds.items() if T.search(k)})
print(conds.most_common(15))
