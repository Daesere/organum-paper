import os, json, sys, time
from concurrent.futures import ThreadPoolExecutor
from mp_api.client import MPRester
R = "raw/"
def dump(name, obj): json.dump(obj, open(R+name, "w"))
with MPRester(os.environ['MP_API_KEY'], use_document_model=False) as m:
    dump("version.json", m.get_database_version()); print("version", m.get_database_version(), flush=True)
    t=time.time()
    mats = m.materials.search(deprecated=False, fields=["material_id"])
    dump("nondeprecated.json", [x["material_id"] for x in mats]); print("materials", len(mats), time.time()-t, flush=True)
    th = m.materials.thermo.search(thermo_types=["GGA_GGA+U"], fields=["material_id","formation_energy_per_atom","chemsys","energy_type","deprecated"])
    dump("thermo.json", [{k:v for k,v in x.items() if not k.startswith("meta")} for x in th]); print("thermo", len(th), time.time()-t, flush=True)
    es = m.materials.electronic_structure.search(fields=["material_id","band_gap","origins"])
    dump("es.json", [{"material_id":x["material_id"],"band_gap":x["band_gap"],"task":[o["task_id"] for o in x["origins"]]} for x in es]); print("es", len(es), time.time()-t, flush=True)
    mg = m.materials.magnetism.search(fields=["material_id","total_magnetization_normalized_formula_units","origins","chemsys","deprecated"])
    dump("mag.json", [{"material_id":x["material_id"],"chemsys":x["chemsys"],"deprecated":x["deprecated"],"mu":x["total_magnetization_normalized_formula_units"],"task":[o["task_id"] for o in x["origins"]]} for x in mg]); print("mag", len(mg), time.time()-t, flush=True)
    tasks = sorted({"mp-"+i for x in es for i in [o for o in [oo["task_id"] for oo in []]]} )
    ids = sorted({t_ for x in json.load(open(R+"es.json")) for t_ in x["task"]} | {t_ for x in json.load(open(R+"mag.json")) for t_ in x["task"]})
    print("task ids", len(ids), flush=True)
    chunks=[ids[i:i+150] for i in range(0,len(ids),150)]
    def get(ch):
        for a in range(4):
            try:
                r = m.materials.tasks.search(task_ids=["mp-"+i for i in ch], fields=["task_id","run_type"])
                return [(x["task_id"], x["run_type"]) for x in r]
            except Exception as ex:
                err=str(ex)[:200]; time.sleep(2)
        print("FAIL", err, flush=True); return []
    out={}
    for j,ch in enumerate(chunks):
        for tid, rt in get(ch): out[tid]=rt
        if j%50==0: print("tasks chunk", j, len(chunks), len(out), time.time()-t, flush=True)
    dump("runtype.json", out); print("done", len(out), flush=True)
