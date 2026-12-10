"""Data check on a synthetic record built from a real loaded row: it matches, and moved copies fail."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import datacheck as D


def test_match_and_altered_copy_fail():
    st = D.Store()
    p = "formation_energy"
    # a formula with exactly one loaded, non-hidden row
    cnt = {}
    for i in st.rows[p]:
        f = st.by_id[i]; cnt.setdefault(f, []).append(i)
    f, (i,) = next((f, v) for f, v in cnt.items() if len(v) == 1 and len(D.parse_formula(f) or {}) >= 2
                   and len(st.by_key[D._key(D.parse_formula(f))]) == 1)
    v = round(st.rows[p][i] / 1e-3)                      # in 10^-3 eV/atom
    o = {"name": "X.a", "doc": f"Formation energy of {f}, from the table.", "feat": "{ }", "v": v,
         "mant": 964853321233100184, "exp": -13 - 3}
    r = D.check_record(st, o)
    assert r["named"] and r["checkable"] and r["matched"] and r["altered_caught"], r
    assert not D.check_record(st, o | {"v": v + 5})["matched"]
    assert not D.check_record(st, o | {"doc": f"Distance to the hull of {f}."})["named"]     # not said to be a formation energy
    assert D.check_record(st, o | {"mant": 5})["prop"] is None
    assert D.parse_lower("nd2fe14b") == [{"Nd": 2, "Fe": 14, "B": 1}]
