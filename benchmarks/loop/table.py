"""The 135 rows of the reasoning test, by a fixed rule from the registry rows. `python table.py` compares them with project/data/arms.csv."""
import collections, csv, json
from pathlib import Path
HERE=Path(__file__).resolve().parent
COLUMNS="id trial drug placebo better gain events patients compEvents compPatients".split()
ALIAS={'ly2189265':'dulaglutide','bi 1356':'linagliptin','comparator: sitagliptin':'sitagliptin','sitagliptin phosphate':'sitagliptin','comparator: sitagliptin phosphate':'sitagliptin','ly3502970':'orforglipron','alogliptin benzoate':'alogliptin','ly2605541':'insulin peglispro','bi 1356 dose 1 once daily':'linagliptin','bi 1356 dose 2 once daily':'linagliptin','bi 1356 dose 3 once daily':'linagliptin'}
def table(path=HERE.parent/'fig2b/arms-v2.jsonl',least=3):
    R=[json.loads(l) for l in open(path)]
    R=[r for r in R if r['family']=='t2d_hba1c' and '+' not in r['drug_key'] and r['drug_key']]
    out=[]
    for r in R:
        d=ALIAS.get(r['drug_key'],r['drug_key'])
        s,c=r['sae_counts'] or (None,None),r['comparator_sae_counts'] or (None,None)
        out.append(dict(trial=r['nct'],arm=r['arm'],drug=d,placebo=r['comparator_type']=='PLACEBO_COMPARATOR',
          better=r['favours_drug'],gain=r['improvement'],events=s[0],patients=s[1],compEvents=c[0],compPatients=c[1],weeks=r['weeks']))
    n=collections.defaultdict(set)
    for r in out:n[r['drug']].add(r['trial'])
    T=[r for r in out if len(n[r['drug']])>=least]
    T.sort(key=lambda r:(r['drug'],r['trial'],r['arm']))
    for i,r in enumerate(T,1): r['id']=f'A{i:03d}'
    return T
cell=lambda x:"" if x is None else str(x).lower() if isinstance(x,bool) else str(x)
if __name__=='__main__':
    ours=[COLUMNS]+[[cell(r[c]) for c in COLUMNS] for r in table()]
    there=list(csv.reader(open(HERE/'project/data/arms.csv',encoding='utf-8')))
    print(len(ours)-1,"rows,","same as" if ours==there else "NOT the same as","project/data/arms.csv")
