"""MAT-READ-6r, code only, no model call: token split and cost scenarios.
  python3 -u cost6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
HERE6R = Path(__file__).resolve().parent
import json,re,glob,sys
sys.path.insert(0,'/home/thoma/Organum/harness')
from organum_harness import llm
D='/home/thoma/organum-data/mat-read-5/6a/'
p=json.load(open(D+'prompts.json'));R=json.load(open('ranks.json'))
exec(open(HERE6R / 'reach6r.py').read().split('tot=collections.Counter()')[0].replace('p=json.load','_=json.load').replace('h=p[0]','h=p[0]'))
import collections
P=llm.PRICE; O,S,H=P[llm.OPUS],P[llm.SONNET],P[llm.HAIKU]
h=p[0]['head']
core=h[h.index("## The library's core"):h.index('## Unit words')]; ud=h[h.index("## The unit words' definitions"):h.index('## The library index')]
ul=h[h.index('## Unit words'):h.index("## The unit words'")]
CPT=2.19
def pos(x): h=x['head']; return (h.index('## The library index'),h[h.index('## The paper ('):])
tok=[];cost=[];calls_t=[]
T=collections.Counter()
for x in p:
    k=x['key']; fs=sorted(glob.glob(D+f'replies/{k}.[12].json'))
    agg=collections.Counter()
    for n,f in enumerate(fs):
        j=json.load(open(f));u=j['usage'];r=j['result']
        b=re.findall(r"^```(\w*)[^\n]*\n(.*?)^```",r,re.S|re.M)
        lean=''.join(c for l,c in b if l=='lean');js=''.join(c for l,c in b if l=='json')
        com=sum(len(c) for c in re.findall(r"/-.*?-/|--[^\n]*",lean,re.S))
        notes=len(r)-len(lean)-len(js)
        out=u['output_tokens'];th=u['output_tokens_details']['thinking_tokens'];vis=out-th
        sh=lambda c: vis*c/len(r)
        a={'un':u['input_tokens'],'cw':u['cache_creation_input_tokens'],'cr':u['cache_read_input_tokens'],'out':out,'think':th,
           'lean':sh(len(lean)-com),'com':sh(com),'json':sh(len(js)),'notes':sh(notes),'ncalls':1}
        calls_t.append((k,n+1,a));agg.update(a)
        if n==0:
            jj=json.loads(js)
            agg['obs']=sh(len(js))*len(json.dumps(jj['observations'],ensure_ascii=False))/len(json.dumps(jj,ensure_ascii=False))
            first=dict(a); first['lean_all']=a['lean']+a['com']
    T.update(agg)
    usd=lambda un,cw,cr,o,pr=O: un*pr[0]+o*pr[1]+cw*pr[2]+cr*pr[3]
    actual=usd(agg['un'],agg['cw'],agg['cr'],agg['out'])
    const=first['cw']+first['cr']-len(x['tail'])/CPT
    moved=max(0,first['cw']-len(x['tail'])/CPT)
    warm=actual-moved*(O[2]-O[3])
    plan=first['think']+first['json']; lt=first['lean_all']
    useddefs=sum(len(ent.get(r['w'],'')) for r in R if r['sec']==k and r['slot']!='unit')
    win=(len(core)+len(ud)+len(ul)+useddefs+len(x['tail']))/CPT+first['json']
    planner=usd(0,len(x['tail'])/CPT,const,plan)
    wS=win*S[0]+lt*S[1]; wH=win*H[0]+lt*H[1]
    # paged planner
    i,paper=pos(x); base=(len(x['head'][:x['head'].index('## Unit words')])+len(ul)+len(ud)+len(paper)+len(x['tail']))/CPT
    rs=[r for r in R if r['sec']==k and r['slot'] in('subject','property','conditions','method')]
    pages=sum(-(-max([r['plain'] for r in rs if r['slot']==s],default=0)//25) for s in ['subject','property','conditions','method'])
    page=25*184/CPT; fetched=pages*page+useddefs/CPT
    paged=usd(0,fetched,base,plan)+sum((base+t*fetched/max(pages,1))*O[3] for t in range(pages))
    cost.append((k,actual,warm,planner+wS,planner+wH,paged+wS,paged+wH,pages,round(base),round(fetched),round(win),round(plan),round(lt),planner,paged,wS,wH))
    tok.append((k,len(fs),agg))
print('TOK')
for k,n,a in tok+[('all',11,T)]:
    print(f"| {k} | {n} | {a['cw']:,.0f} | {a['cr']:,.0f} | {a['un']} | {a['out']:,.0f} | {100*a['think']/a['out']:.0f}% | {100*a['lean']/a['out']:.0f}% | {100*a['com']/a['out']:.0f}% | {100*a['json']/a['out']:.0f}% | {100*a['notes']/a['out']:.1f}% |")
print('COST')
for c in cost: print(c[0],['%.3f'%v for v in c[1:7]],c[7:13],['%.3f'%v for v in c[13:]])
print(['%.2f'%sum(c[i] for c in cost) for i in range(1,7)],[sum(c[i] for c in cost) for i in range(7,13)])
