import json,gzip,glob,collections,sys
sys.path[:0]=['/home/user/organum-paper/benchmarks/corrections']
import demo
D,S=demo.saved(); want={r['nct'] for r in D['arms'].values()}
out={}
for f in sorted(glob.glob('/mnt/project-files/fig2a/snapshot-2026-12-18/pages/*.gz')):
    for s in json.loads(gzip.decompress(open(f,'rb').read()))['studies']:
        p=s['protocolSection']; n=p['identificationModule']['nctId']
        if n in want:
            m=p['statusModule']; out[n]={k:(m.get(k+'DateStruct') or {}).get('date') for k in ('resultsFirstPost','lastUpdatePost')}
            out[n]['sub']=m.get('resultsFirstSubmitDate'); out[n]['last']=m.get('lastUpdateSubmitDate')
json.dump(out,open('/tmp/dates.json','w'))
later=[n for n,d in out.items() if d['last'] and d['resultsFirstPost'] and d['last']>d['resultsFirstPost'][:10]]
print(len(want),len(out),'last update submitted after first results posting:',len(later))
print(collections.Counter(d['resultsFirstPost'][:4] for n,d in out.items() if n in later))
