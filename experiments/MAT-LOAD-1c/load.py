"""MAT-LOAD-1c, steps 1 and 4: turn the cached Materials Project responses into observation rows.

Reads the raw responses saved by `fetch.py` (one pinned release), keeps non-deprecated entries
computed with GGA or GGA+U, and writes, for each property, every entry's chemical system count
(`counts.csv`) and the rows of the chemical systems with at least MIN entries.

Usage: python -I load.py RAW_DIR OUT_DIR
"""
import csv
import hashlib
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "harness"))
from organum_harness import core  # noqa: E402

MIN = 25
RUN_TYPES = {"GGA", "GGA+U"}
ENERGY_TYPES = {"GGA", "GGA+U"}
PROPS = {
    "band_gap": {"unit": "eV", "derived": "band gap from the MP electronic-structure calculation"},
    "formation_energy": {"unit": "eV/atom",
                         "derived": "formation energy per atom from the GGA/GGA+U total energy "
                                    "with MP2020 corrections and the elemental references"},
    "magnetic_moment": {"unit": "muB/formula unit",
                        "derived": "total magnetisation normalised to a formula unit, from the "
                                   "MP magnetism calculation"},
}


def mp_number(alpha: str) -> int:
    """The legacy number of a Materials Project ID: 'mp-aaaabcdl' is 'mp-19017'."""
    s = alpha.split("-", 1)[1]
    n = 0
    for ch in s:
        n = n * 26 + (ord(ch) - ord("a"))
    return n


def main(raw: Path, out: Path):
    out.mkdir(parents=True, exist_ok=True)
    rd = lambda name: json.loads((raw / name).read_text())
    version = rd("version.json")
    live = set(rd("nondeprecated.json"))
    thermo, es, mag, rt = rd("thermo.json"), rd("es.json"), rd("mag.json"), rd("runtype.json")
    chemsys = {x["material_id"]: x["chemsys"] for x in thermo} | {x["material_id"]: x["chemsys"] for x in mag}
    raw_counts = {"release": version, "non-deprecated materials": len(live)}
    sel = {p: {} for p in PROPS}
    drops = {p: Counter() for p in PROPS}

    for x in thermo:
        d = drops["formation_energy"]
        if x["material_id"] not in live or x.get("deprecated"): d["not among the non-deprecated materials"] += 1
        elif x["energy_type"] not in ENERGY_TYPES: d["energy type not GGA or GGA+U"] += 1
        elif x["formation_energy_per_atom"] is None: d["no value"] += 1
        else: sel["formation_energy"][x["material_id"]] = x["formation_energy_per_atom"]
    for x in es:
        d, m = drops["band_gap"], x["material_id"]
        if m not in live: d["not among the non-deprecated materials"] += 1
        elif not x["task"]: d["no source calculation"] += 1
        elif any(rt.get(t) not in RUN_TYPES for t in x["task"]): d["a source calculation is not GGA or GGA+U"] += 1
        elif x["band_gap"] is None: d["no value"] += 1
        elif m not in chemsys: d["no chemical system"] += 1
        else: sel["band_gap"][m] = x["band_gap"]
    for x in mag:
        d, m = drops["magnetic_moment"], x["material_id"]
        if m not in live or x["deprecated"]: d["not among the non-deprecated materials"] += 1
        elif not x["task"]: d["no source calculation"] += 1
        elif any(rt.get(t) not in RUN_TYPES for t in x["task"]): d["a source calculation is not GGA or GGA+U"] += 1
        elif x["mu"] is None: d["no value"] += 1
        else: sel["magnetic_moment"][m] = x["mu"]

    summary = {"release": version, "min entries per group": MIN, "properties": {}}
    for p, vals in sel.items():
        by_sys = defaultdict(list)
        for m, v in vals.items():
            by_sys[chemsys[m]].append(m)
        counts = Counter({k: len(v) for k, v in by_sys.items()})
        groups = {k for k, n in counts.items() if n >= MIN}
        with (out / f"counts_{p}.csv").open("w", newline="") as f:
            w = csv.writer(f); w.writerow(["chemical system", "entries"])
            for k in sorted(counts): w.writerow([k, counts[k]])
        k, ints = core.whole_numbers([vals[m] for g in sorted(groups) for m in sorted(by_sys[g])])
        rows, i = [], 0
        for g in sorted(groups):
            for m in sorted(by_sys[g]):
                num = mp_number(m)
                rows.append({"id": num, "feat": {"system": sorted(g.split("-"))}, "value": ints[i],
                             "source": num, "kind": "simulation", "derived_from": []})
                i += 1
        (out / f"rows_{p}.json").write_text(json.dumps(rows, separators=(",", ":")) + "\n")
        summary["properties"][p] = {
            "unit": PROPS[p]["unit"], "entries with a value": len(vals),
            "chemical systems": len(counts), "systems with >= MIN entries": len(groups),
            "entries in those systems": len(rows), "exponent k (unit 10^k)": k,
            "dropped": dict(drops[p])}
        print(p, summary["properties"][p], flush=True)
    summary["sha256 of raw responses"] = {n: hashlib.sha256((raw / n).read_bytes()).hexdigest()
                                          for n in ("thermo.json", "es.json", "mag.json", "runtype.json", "nondeprecated.json")}
    (out / "summary.json").write_text(json.dumps(summary, indent=1) + "\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
