"""MAT-READ-0: the curriculum order of the corpus, and how connected it is.

Defining sources come first, in dependency order among themselves; then the screened papers, each
after every set member it cites (OpenAlex references), ties broken by date, then id. A cycle (rare,
from preprint/journal version merging) is broken at the earliest-dated member; each break is counted.

Usage: python3 -I order.py WORKDIR SCREEN_JSON OUT_ORDER_JSON    (needs requests)
WORKDIR holds sources.json and selected.json. OUT_ORDER_JSON lists the texts in reading order with
the set members each cites; the texts themselves are not committed."""
import heapq, json, statistics, sys
from collections import Counter, defaultdict
from pathlib import Path
import requests

work, screen, out = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
src = [r for r in json.loads((work / "sources.json").read_text()) if not r.get("failed")]
sel = json.loads((work / "selected.json").read_text())
kept = [p for p in sel if not screen.get("papers/" + p["arxiv"].replace("/", "_"))]
dropped = len(sel) - len(kept)

nodes = {}   # openalex id -> record
refs = {}
ids = [s["openalex"] for s in src]
r = requests.get("https://api.openalex.org/works", timeout=60, params={
    "filter": "openalex:" + "|".join(ids), "per-page": 50, "select": "id,publication_date,referenced_works"}).json()
sdate = {w["id"].rsplit("/", 1)[1]: (w["publication_date"], [x.rsplit("/", 1)[1] for x in w["referenced_works"]])
         for w in r["results"]}
for s in src:
    d, rf = sdate[s["openalex"]]
    nodes[s["openalex"]] = {"kind": "source", "key": s["key"], "title": s["title"], "date": d, "role": s["role"]}
    refs[s["openalex"]] = rf
for p in kept:
    nodes[p["openalex"]] = {"kind": "paper", "key": p["arxiv"], "title": p["title"], "date": p["date"], "layer": p["layer"]}
    refs[p["openalex"]] = p["refs"]
cites = {k: sorted(set(v) & nodes.keys() - {k}) for k, v in refs.items()}


def topo(group):
    """Kahn's algorithm over `group`, edges to members of `group` only; earliest (date, key) first."""
    g = set(group); indeg = {k: len([c for c in cites[k] if c in g]) for k in g}
    users = defaultdict(list)
    for k in g:
        for c in cites[k]:
            if c in g: users[c].append(k)
    key = lambda k: (nodes[k]["date"], nodes[k]["key"], k)
    heap = [(key(k), k) for k in g if indeg[k] == 0]; heapq.heapify(heap)
    res, breaks, left = [], 0, set(g)
    while left:
        if not heap:
            k = min(left, key=key); breaks += 1; indeg[k] = 0; heapq.heappush(heap, (key(k), k))
        _, k = heapq.heappop(heap)
        if k not in left: continue
        left.discard(k); res.append(k)
        for u in users[k]:
            indeg[u] -= 1
            if indeg[u] == 0 and u in left: heapq.heappush(heap, (key(u), u))
    return res, breaks


s_order, b1 = topo([k for k in nodes if nodes[k]["kind"] == "source"])
p_order, b2 = topo([k for k in nodes if nodes[k]["kind"] == "paper"])
# papers after the sources they cite is automatic (sources come first); within papers by topo above.
order = s_order + p_order
pos = {k: i for i, k in enumerate(order)}
assert all(pos[c] < pos[k] for k in order if nodes[k]["kind"] == "paper" for c in cites[k]
           if nodes[c]["kind"] == "source" or b2 == 0)
out.write_text(json.dumps([{"rank": i + 1, **nodes[k], "openalex": k,
                            "cites_in_set": [nodes[c]["key"] for c in cites[k]]}
                           for i, k in enumerate(order)], indent=1) + "\n")

papers = [k for k in order if nodes[k]["kind"] == "paper"]
to_src = [k for k in papers if any(nodes[c]["kind"] == "source" for c in cites[k])]
to_pap = [k for k in papers if any(nodes[c]["kind"] == "paper" for c in cites[k])]
none = [k for k in papers if not cites[k]]
par = {k: k for k in nodes}
def find(x):
    while par[x] != x: par[x] = par[par[x]]; x = par[x]
    return x
for k in nodes:
    for c in cites[k]: par[find(k)] = find(c)
comp = Counter(find(k) for k in nodes)
indeg = Counter(c for k in papers for c in cites[k] if nodes[c]["kind"] == "paper")
print(json.dumps({
    "defining sources": len(s_order), "papers selected": len(sel), "dropped by screen": dropped, "papers kept": len(papers),
    "papers with no cited predecessor in the set": len(none),
    "papers citing a defining source directly": len(to_src), "papers citing another paper in the set": len(to_pap),
    "edges: paper->source": sum(1 for k in papers for c in cites[k] if nodes[c]["kind"] == "source"),
    "edges: paper->paper": sum(indeg.values()),
    "median / max cited-in-set per paper": [statistics.median(len(cites[k]) for k in papers), max(len(cites[k]) for k in papers)],
    "papers cited by another paper in the set": len(indeg), "max times a paper is cited in the set": max(indeg.values(), default=0),
    "weakly connected components (sources+papers)": len(comp), "largest component": max(comp.values()),
    "layers": dict(sorted(Counter(nodes[k]["layer"] for k in papers).items())), "cycles broken": [b1, b2]}, indent=1))
