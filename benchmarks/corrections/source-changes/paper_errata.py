import json,urllib.request,urllib.parse,collections,time
L=json.load(open('/tmp/look.json')); by=collections.defaultdict(set)
for n,v in L['refs'].items():
    for r in v:
        if r.get('pmid') and r.get('type') in('RESULT','DERIVED'): by[r['pmid']].add(n)
ids=sorted(by); out=[]; got=0
def get(q,size=100):
    u='https://www.ebi.ac.uk/europepmc/webservices/rest/search?'+urllib.parse.urlencode({'query':q,'format':'json','resultType':'core','pageSize':size})
    return json.load(urllib.request.urlopen(u,timeout=60))['resultList']['result']
for i in range(0,len(ids),50):
    for r in get('SRC:MED AND ('+' OR '.join('EXT_ID:'+x for x in ids[i:i+50])+')'):
        got+=1
        for c in (r.get('commentCorrectionList') or {}).get('commentCorrection',[]):
            if 'rrat' in c['type'] or 'etract' in c['type'] or 'orrected' in c['type']: out.append((r['pmid'],sorted(by[r['pmid']]),c['type'],c.get('id'),c.get('reference'),r['title'][:90]))
    time.sleep(.5)
json.dump(out,open('/tmp/err.json','w'))
print(len(ids),'papers',got,'found',collections.Counter(o[2] for o in out),len({o[0] for o in out}),'papers',len({n for o in out for n in o[1]}),'trials')
e=[o[3] for o in out if o[2]=='Erratum in' and o[3]]
for r in get('SRC:MED AND ('+' OR '.join('EXT_ID:'+x for x in e[:80])+')'): print(r['pmid'],r.get('title','')[:60],'|',(r.get('abstractText') or '')[:260],'|OA',r.get('isOpenAccess'))
