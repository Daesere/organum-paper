import json,sys
sys.path[:0]=['/home/user/organum-paper/benchmarks/corrections']
import demo
D,S=demo.saved(); late=set(json.load(open('/tmp/late.json')))
c=[sum(i.split('|')[0] in late for i in x['pool']) for x,*_ in S]
print(len(S),'decisions;',sum(v>0 for v in c),'use at least one arm of a trial changed after posting; mean',sum(c)/len(c))
