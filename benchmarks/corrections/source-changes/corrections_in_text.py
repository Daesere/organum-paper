import json,gzip,glob,re,sys,collections
sys.path[:0]=['/home/user/organum-paper/benchmarks/corrections']
import demo
D,S=demo.saved(); want={r['nct'] for r in D['arms'].values()}
pat=re.compile(r'(erratum|errata|corrected (?:data|result|value|analys|number|count)|(?:data|results?|values?|record|number|analysis)[^.]{0,60}(?:were|was|been|have been|has been) (?:corrected|revised|updated)|(?:error|mistake|incorrect)[^.]{0,80}(?:posted|reported|previous|originally|entered)|(?:previous|originally|initially)[a-z]* (?:posted|reported|submitted)[^.]{0,80}(?:error|incorrect|updated|corrected|revised))',re.I)
def strings(o,p=''):
    if isinstance(o,dict):
        for k,v in o.items(): yield from strings(v,p+'/'+k)
    elif isinstance(o,list):
        for v in o: yield from strings(v,p)
    elif isinstance(o,str): yield p,o
hits=[]; pm={}; keys=collections.Counter(); n=0
fs=sorted(glob.glob('/mnt/project-files/fig2a/snapshot-2026-12-18/pages/*.gz'))
for f in fs:
    for s in json.loads(gzip.decompress(open(f,'rb').read()))['studies']:
        i=s['protocolSection']['identificationModule']['nctId']; n+=1
        if i in want:
            pm[i]=(s['protocolSection'].get('referencesModule') or {}).get('references') or []
        for p,t in strings(s.get('resultsSection') or {}):
            m=pat.search(t)
            if m: hits.append((i,i in want,p,t[max(0,m.start()-150):m.end()+200]))
json.dump({'hits':hits,'refs':pm},open('/tmp/look.json','w'))
print(n,'trials read;',len({h[0] for h in hits}),'with such words;',len({h[0] for h in hits if h[1]}),'of ours')
strong=[h for h in hits if re.search(r'post(ed|ing)|clinicaltrials|registry|record',h[3],re.I) and re.search('correct|error|revis',h[3],re.I)]
print(len({h[0] for h in strong}),'mention the posting/record')
for h in [h for h in hits if h[1]][:14]: print('OURS',h[0],h[2][-40:],'|',h[3][:380].replace('\n',' '))
for h in strong[:22]: print(h[0],h[2][-30:],'|',h[3][:380].replace('\n',' '))
rt=collections.Counter(r.get('type') for v in pm.values() for r in v); print(rt, sum(bool(r.get('retractions')) for v in pm.values() for r in v),'retracted refs', len({i for i,v in pm.items() if any(r.get('pmid') and r.get('type') in('RESULT','DERIVED') for r in v)}),'trials with result papers')
