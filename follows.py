"""Which of the paper's Python computes what which Lean definition says. `organum check` runs both on the
recorded observations and on made-up inputs, and fails if they differ.

The benchmark files are left as they were run: each function here only hands them their input.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "benchmarks" / "fig2a"))
import arms, calibration, opus_in_organum, retest, score  # noqa: E402

from organum import follows  # noqa: E402

LOCKED = "Results.score Results.stated Results.locked"      # the 185 locked trials
PAST = "Results.score Results.stated Results.past"          # the 460 past trials
EARLIER = "Results.earlier.map Results.Trial.record"
TESTED = [f"((Results.locked.map Results.Case.trial)[{i}]?.getD (Results.Trial.mk 0 0 0 0 0 0 0 0 false)).fields" for i in (0, 90, 184)]


def split(l):
    return [p for p, _ in l], [int(y) for _, y in l]


def chances(at_least=1):
    """Made-up inputs count when every prediction is a probability and there are enough of them."""
    return lambda l: len(l) >= at_least and all(0 <= p <= 1 for p, _ in l)


@follows("brier")
def brier(p, y):
    return score.brier(p, y)


@follows("meanBrier", data=[LOCKED, PAST], when=chances())
def mean_brier(l):
    return calibration.report(*split(l))["brier"] if len(l) >= 5 else sum(score.brier(p, y) for p, y in l) / len(l)


@follows("Results.observed", data=[LOCKED, PAST], when=chances(5))
def observed(l):
    return calibration.report(*split(l))["observed"]


@follows("Results.meanPrediction", data=[LOCKED, PAST], when=chances(5))
def mean_prediction(l):
    return calibration.report(*split(l))["mean_prediction"]


@follows("Results.reliability", data=[LOCKED, PAST], when=chances(5))
def reliability(l):
    return calibration.murphy(*split(l))[0]


@follows("Results.resolution", data=[LOCKED, PAST], when=chances(5))
def resolution(l):
    return calibration.murphy(*split(l))[1]


@follows("Results.spiegelhalter2", data=[LOCKED, PAST], when=chances())
def spiegelhalter_squared(l):
    return calibration.spiegelhalter(*split(l))[0] ** 2


def rows(earlier):
    return [{**vars(r.fields), "excludes_null": r.excluded} for r in earlier]


@follows("baseRate", data=[(EARLIER, x) for x in TESTED], when=lambda e, x: len(e) > 0)
def base_rate(earlier, x):
    return arms.base_rate(rows(earlier), arms.fields(vars(x)))[0]


@follows("shrunkRate", data=[(EARLIER, x, "50") for x in TESTED],
         when=lambda e, x, m: len(e) > 0 and m > 0, exact=True)
def shrunk_rate(earlier, x, m):
    return retest.predict(rows(earlier), vars(x), m)["p"]


@follows("adjusted", when=lambda fit, p: 0 <= p <= 1, exact=True)
def adjusted(fit, p):
    return opus_in_organum.adjusted([(r.stated, r.excluded) for r in fit], p)
