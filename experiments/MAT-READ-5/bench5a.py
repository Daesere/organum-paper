"""MAT-READ-5a step 3, code only: writes bench5a.json, a fixed test of stage 2 on 60 numbers, and answers4d.json, 4d's answers on them.

The numbers: the first 20 of each stratum in bench5a_draw.py's seed-1 order, but one. Left out by hand: 2103.17110 S264.v2 (the
"0.5" of "34 +/- 0.5" is an uncertainty, not an observation).

The acceptable words are my reading, per slot, from the frozen library index, by these rules:
 - several words are accepted where each says something true: a specific word and the general one for the same thing (a functional
   and "meta-GGA" or "DFT"), two library words for one quantity, the copy word and the functional for a computed value that is cited;
 - "none" is accepted where the text shown states nothing the slot would record; it is not accepted where the text states a subject,
   or a field or temperature that a conditions word records;
 - "new" means no library word fits (the reduced mass, a CrI3/WSe2 junction);
 - for a value only cited, the technique word is accepted only where the text shown says the value was measured.
bench5a.json holds the stage-2 inputs: stage-1 labels (read r1), the blocks the 60 sit in (every number of each, the 60 marked),
the unit words, the methods sections and the index 4d's stage 2 saw. `prompts(bench)` builds the stage-2 prompts for the 60 alone."""
import json
from pathlib import Path

from words5a import DATA, SLOTS, load, resolver

HERE = Path(__file__).resolve().parent
P1, P2 = "2104.10991", "2103.17110"


def w(s: str) -> list[str]:
    """'b.X c.Y none' -> ['W3b.X', 'W3c.Y', 'none']."""
    return [{"b": "W3b", "c": "W3c"}.get(x.split(".")[0], x.split(".")[0]) + ("." + x.split(".", 1)[1] if "." in x else "") for x in s.split()]


COMPOUND = "Xin2021.Compound Pal2021.Compound Jana2021.Solid2021"
BULK, MONO, MONOSE = f"c.BulkTmdcCompound {COMPOUND}", f"b.MonolayerCompound {COMPOUND}", f"c.MonolayerCompoundExtension {COMPOUND}"
DFT = "c.MetaGGAFunctional b.Dft Capelle2006.DftMethod Hasnip2014.Method"
SCAN, MGGAC, RMGGAC = (f"c.ScanFunctional {DFT} c.TableColumnBandGapMethod", f"c.MGGACFunctional {DFT} c.TableColumnBandGapMethod",
                       f"c.RMGGACFunctional {DFT} c.TableColumnBandGapMethod")
COPY = "c.LiteratureCopyMethod"
TECH = f"{COPY} b.ExperimentalMeasurement b.MagnetoOpticalMeasurement"
GAP_C = "c.BandGap Capelle2006.FundamentalGap Borlido2020.GeneralizedKohnShamGap"
GAP_X = "c.BandGap Capelle2006.FundamentalGap c.ExperimentalBandGap"
GCOND = "none Jana2021.Conditions2021 c.BandGapConditions b.Thickness"
XCOND = "none c.ExperimentalConditions2 c.BandGapConditions b.Thickness"
SETS = "b.BandGapDataset b.FunctionalSubject"
ERR = "b.ErrorStatistic"
MAE, MARE = f"b.MeanAbsoluteError {ERR}", f"c.MeanAbsoluteRelativeError {ERR}"
ECOND = "none Jana2021.Conditions2021 c.BenchmarkConditions"
PT, PCOND = "Jana2021.PhaseTransitionPressure", "none Jana2021.Conditions2021"
ENV = "none b.ExperimentalConditions"
G = "b.GFactor c.ExcitonGFactor"
STATE = f"{MONO} b.CarrierState"


def row(subject, prop, conditions, method):
    return dict(zip(SLOTS, (w(subject), w(prop), w(conditions), w(method))))


def gap(subject, column):
    if column == "Exp":
        return row(subject, GAP_X, XCOND, f"b.ExperimentalMeasurement {COPY} c.TableColumnBandGapMethod")
    return row(subject, GAP_C, GCOND, column)


BENCH = {
    # the band-gap table
    (P1, "T3r13c2.v1"): gap(MONOSE, "Exp"), (P1, "T3r11c3.v1"): gap(MONO, SCAN), (P1, "T3r16c3.v1"): gap(COMPOUND, SCAN),
    (P1, "T3r12c4.v1"): gap(MONOSE, MGGAC), (P1, "T3r8c2.v1"): gap(BULK, "Exp"), (P1, "T3r6c4.v1"): gap(BULK, MGGAC),
    (P1, "T3r7c3.v1"): gap(BULK, SCAN), (P1, "T3r4c3.v1"): gap(BULK, SCAN), (P1, "T3r4c5.v1"): gap(BULK, RMGGAC),
    (P1, "T3r12c2.v3"): gap(MONOSE, "Exp"), (P1, "T3r11c2.v2"): gap(MONO, "Exp"), (P1, "T3r16c2.v1"): gap(COMPOUND, "Exp"),
    (P1, "T3r10c2.v2"): gap(COMPOUND, "Exp"), (P1, "T3r8c4.v1"): gap(BULK, MGGAC), (P1, "T3r5c4.v1"): gap(BULK, MGGAC),
    (P1, "T3r14c3.v1"): gap(MONO, SCAN), (P1, "T3r15c2.v1"): gap(MONO, "Exp"), (P1, "T3r17c5.v1"): gap(COMPOUND, RMGGAC),
    (P1, "T3r8c5.v1"): gap(BULK, RMGGAC), (P1, "T3r4c4.v1"): gap(BULK, MGGAC),
    # other tables
    (P1, "T5r14c4.v1"): row(f"{SETS} c.PPS5Benchmark", MAE, ECOND, RMGGAC),
    (P1, "T2r5c3.v1"): row(SETS, f"c.BulkModulusMAE {MAE}", ECOND, MGGAC),
    (P1, "T4r8c5.v1"): row(COMPOUND, PT, PCOND, RMGGAC),
    (P1, "T4r9c4.v1"): row(COMPOUND, PT, PCOND, MGGAC),
    (P1, "T2r15c3.v1"): row(f"{SETS} none", MARE, ECOND, MGGAC),
    (P1, "T4r6c3.v1"): row(COMPOUND, PT, PCOND, f"{SCAN} {COPY}"),
    (P1, "T5r3c4.v1"): row(SETS, MAE, ECOND, RMGGAC),
    (P1, "T4r6c5.v1"): row(COMPOUND, PT, PCOND, RMGGAC),
    (P1, "T1r2c2.v1"): row(SETS, MAE, ECOND, SCAN),
    (P1, "T5r11c3.v1"): row(SETS, MAE, ECOND, f"{MGGAC} {COPY}"),
    (P1, "T5r17c3.v1"): row(SETS, MAE, ECOND, f"{MGGAC} {COPY}"),
    (P1, "T1r3c4.v1"): row(SETS, MARE, ECOND, RMGGAC),
    (P1, "T2r14c3.v1"): row(f"{SETS} none", MAE, ECOND, MGGAC),
    (P1, "T5r18c3.v1"): row(SETS, MAE, ECOND, f"{MGGAC} {COPY}"),
    (P1, "T4r8c2.v1"): row(COMPOUND, PT, "none c.ExperimentalConditions2", f"b.ExperimentalMeasurement {COPY}"),
    (P1, "T4r6c4.v1"): row(COMPOUND, PT, PCOND, MGGAC),
    (P1, "T5r15c4.v1"): row(SETS, MAE, ECOND, RMGGAC),
    (P2, "T2r1c30.v1"): row(f"c.HBNEncapsulatedHost {MONO}", "new", ENV, COPY),
    (P1, "T5r14c2.v1"): row(f"{SETS} c.PPS5Benchmark", MAE, ECOND, f"{SCAN} {COPY}"),
    (P2, "T2r1c41.v1"): row(f"c.HBNEncapsulatedHost {MONO}", "new", ENV, COPY),
    # prose
    (P2, "S157.v1"): row(f"c.HBNEncapsulatedHost {STATE} c.AExciton", G, ENV, f"{COPY} b.ModelEstimate"),
    (P2, "S157.v2"): row(f"c.HBNEncapsulatedHost {STATE} c.AExciton", G, ENV, f"{COPY} b.ExperimentalMeasurement"),
    (P2, "S430.v1"): row(f"c.HBNEncapsulatedHost {STATE}", "new", ENV, TECH),
    (P2, "S426.v2"): row(f"c.HBNEncapsulatedHost {STATE} none", "new", ENV, TECH),
    (P2, "S209.v4"): row(STATE, G, ENV, TECH),
    (P2, "S475.v5"): row(STATE, "Arora2021.ExcitonRadius c.ExcitonRadiusState", f"{ENV} b.Thickness", COPY),
    (P1, "S123.v1"): row(SETS, f"c.COH41Benchmark {MAE}", ECOND, SCAN),
    (P2, "S315.v11"): row(f"c.MonolayerCompoundExtension {COMPOUND} b.CarrierState", "b.PolarizationSaturationField", ENV, TECH),
    (P2, "S205.v10"): row(STATE, G, ENV, TECH),
    (P2, "S109.v1"): row("b.CarrierState b.MonolayerClass", G, "b.ExperimentalConditions", TECH),
    (P1, "S122.v2"): row(SETS, f"c.COH41Benchmark {MAE}", ECOND, MGGAC),
    (P2, "S128.v3"): row(f"c.MonolayerCompoundExtension {COMPOUND} b.CarrierState", f"c.LowerConductionBandGFactor b.GFactor", ENV, COPY),
    (P2, "S305.v1"): row("c.InterlayerExciton b.CarrierState", f"c.InterlayerExcitonGFactor {G}", ENV, TECH),
    (P2, "S498.v6"): row("new b.MonolayerCompound", "b.ExchangeField", ENV, TECH),
    (P2, "S212.v2"): row("b.CarrierState b.MonolayerClass new", G, ENV, TECH),
    (P1, "S107.v1"): row(SETS, MARE, ECOND, SCAN),
    (P1, "S140.v2"): row(COMPOUND, GAP_X, "none c.ExperimentalConditions2", f"b.ExperimentalMeasurement {COPY}"),
    (P2, "S475.v20"): row(f"c.HBNEncapsulatedHost {STATE}", "Arora2021.ExcitonRadius c.ExcitonRadiusState", f"{ENV} b.Thickness", COPY),
    (P2, "S179.v7"): row(STATE, G, ENV, TECH),
    (P2, "S466.v1"): row(STATE, "new", "none", COPY),
}


def stratum(paper, number):
    return "prose" if number.startswith("S") else "band-gap table" if paper == P1 and number.startswith("T3r") else "other tables"


def block_text(block: dict, ids: list[str]) -> str:
    """One block's part of a stage-2 prompt, as staged_4b.numbers_text writes it, for the numbers `ids`."""
    units = {}
    for n in block["numbers"]:
        if n["id"] in ids:
            units.setdefault(n["unit"], []).append(n)
    return f"[block {block['block']}]\n" + "\n\n".join(
        f"[{u}] {ns[0]['context']}\n{ns[0]['caption']}numbers:\n" + "\n".join(n["number_line"] for n in ns) for u, ns in units.items())


def prompts(bench: dict) -> list[dict]:
    """The stage-2 prompts for the bench numbers alone, per paper in batches of at most 60 numbers. Per batch: the block-decision
    prompt, and a function from the voted blocks to the per-number prompt. No new words carried over from earlier batches."""
    import sys
    sys.path.insert(0, str(HERE.parents[1] / "harness"))
    from organum_harness import llm, staged_4b, staged_4c
    out = []
    for k, paper in bench["papers"].items():
        head = staged_4c.P2H % (bench["unit_block"], paper["methods"] or "(none found)", bench["index"])
        batches: list[list] = []
        for b in paper["blocks"]:
            ids = [n["id"] for n in b["numbers"] if n["bench"]]
            if batches and sum(len(i) for _, i in batches[-1]) + len(ids) <= 60:
                batches[-1].append((b, ids))
            else:
                batches.append([(b, ids)])
        for batch in batches:
            tail = llm.CUT + staged_4b.P2TAIL % ("", "\n\n".join(block_text(b, ids) for b, ids in batch))
            out.append({"paper": k, "ids": [i for _, ids in batch for i in ids], "blocks_prompt": head + tail + staged_4b.ASK_BLOCKS,
                        "numbers_prompt": lambda blocks, h=head, t=tail: h + t + staged_4b.ASK_NUMBERS % json.dumps(blocks, ensure_ascii=False)})
    return out


def main():
    data = load()
    res = resolver(data["words"], data["retired"])
    index_words = {ln.split(" | ")[1] for ln in data["index"].splitlines()}
    for key, slots in BENCH.items():
        for s, acc in slots.items():
            bad = [x for x in acc if x not in index_words and x not in ("none", "new")]
            assert not bad, (key, s, bad)
    count = {}
    for k, n in BENCH:
        count[stratum(k, n)] = count.get(stratum(k, n), 0) + 1
    assert len(BENCH) == 60 and set(count.values()) == {20}, count
    sent = json.loads((DATA / "prompts.json").read_text()).values()
    papers = {}
    for k in (P1, P2):
        items = data["reads"][f"{k}/r1"]["items"]
        wanted = [items[n]["block"] for p, n in BENCH if p == k]
        blocks = []
        for b in dict.fromkeys(it["block"] for it in items.values() if it["block"] in wanted):
            blocks.append({"block": b, "numbers": [{"id": n, "bench": (k, n) in BENCH, **{f: it[f] for f in ("unit", "value", "context", "caption", "number_line")}}
                                                   for n, it in items.items() if it["block"] == b]})
            whole = block_text(blocks[-1], [n["id"] for n in blocks[-1]["numbers"]])
            assert any(whole in p for p in sent), (k, b, "this block's text is not what 4d sent")
        papers[k] = {"methods": data["methods"][k], "stage1_labels": data["labels"][f"{k}/r1"], "blocks": blocks}
    bench = {"about": "MAT-READ-5a: stage 2 on 60 numbers. acceptable[slot]: library words, \"none\", or \"new\" (no library word fits). See bench5a.py.",
             "numbers": [{"paper": k, "id": n, "stratum": stratum(k, n), "acceptable": s} for (k, n), s in BENCH.items()],
             "papers": papers, "unit_block": data["unit_block"], "index": data["index"], "words": sorted(data["words"]),
             "retired": data["retired"]}
    (HERE / "bench5a.json").write_text(json.dumps(bench, indent=1, ensure_ascii=False) + "\n")

    def of(read, i, sample=None):
        it = data["reads"][read]["items"][i]
        return it["final"] if sample is None else it["samples"][sample]
    ids = [(k, n) for k, n in BENCH]
    answers = {"final": [{f"{k}/{n}": of(f"{k}/{r}", n) for k, n in ids} for r in ("r1", "r2")],
               "block": [{f"{k}/{n}": of(f"{k}/{r}", n, i) for k, n in ids} for r in ("r1", "r2") for i in range(3)]}
    (HERE / "answers4d.json").write_text(json.dumps(answers, indent=1, ensure_ascii=False) + "\n")
    built = prompts(bench)
    print(count, "; blocks", {k: len(v["blocks"]) for k, v in papers.items()}, "; rerun batches", len(built),
          "; mean blocks-prompt chars", sum(len(x["blocks_prompt"]) for x in built) // len(built))


if __name__ == "__main__":
    main()
