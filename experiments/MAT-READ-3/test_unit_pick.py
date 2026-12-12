"""check_unit_pick of run3g.py: a pick of another dimension or another scale is NEW. Run: python3 test_unit_pick.py"""
import run3g
from organum_harness import staged_3c

KNOWN = staged_3c.known_units([{"concepts": [{"ok": True, "qname": "T.meV", "symbols": ["meV"], "mant": 1602176634, "exp": -31,
                                             "dim": {"length": 2, "mass": 1, "time": -2}}]}])
EV, MEV = "Organum.Materials.U.eV", "T.meV"


def check(pick, symbol):
    return run3g.check_unit_pick({"pick": pick}, {"symbol": symbol}, KNOWN)


for pick, symbol in ((EV, "eV"), (MEV, "meV")):
    assert check(pick, symbol) == {"pick": pick, "dim_check": "ok"}, (pick, symbol)
for pick, symbol in ((EV, "meV"), (MEV, "eV")):
    r = check(pick, symbol)
    assert r["pick"] == "NEW" and r["rejected"] == pick and "scale" in r["reason"], (pick, symbol, r)
r = check(EV, "J/m2")
assert r["pick"] == "NEW" and "dimension" in r["reason"], r
assert check(EV, "°C")["pick"] == EV and "not checked" in check(EV, "°C")["dim_check"]

# per atom, per formula unit, μB
ATOM, BOHR = "Organum.Materials.U.eVPerAtom", "Organum.Materials.U.bohrPerFormulaUnit"
for symbol in ("eV/atom", "eV per atom", "eV atom-1", "eV/at", "eV/f.u.", "eV per formula unit"):
    assert check(ATOM, symbol)["pick"] == ATOM, symbol
    r = check(EV, symbol)
    assert r["pick"] == "NEW" and r["rejected"] == EV, (symbol, r)
for symbol in ("μB", "µB", "mu_B", "μB/f.u.", "µB/atom", "μB per formula unit"):
    assert check(BOHR, symbol)["pick"] == BOHR, (symbol, check(BOHR, symbol))
assert check(ATOM, "eV")["pick"] == "NEW" and check(ATOM, "meV/atom")["pick"] == "NEW" and check(EV, "μB")["pick"] == "NEW"
# a defined word that counts the atom as no unit is taken only for a symbol it lists
KNOWN["T.meVPerAtom"] = dict(KNOWN[MEV], symbols=["meV/atom"])
assert check("T.meVPerAtom", "meV/atom")["pick"] == "T.meVPerAtom" and check(MEV, "meV/atom")["pick"] == "NEW"
print("ok")
