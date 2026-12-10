"""Formula-token finding shared by snowball.py (rule a) and screen.py."""
import re

ELEMENTS = set("H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar K Ca Sc Ti V Cr Mn Fe Co Ni Cu Zn Ga Ge As Se Br Kr "
               "Rb Sr Y Zr Nb Mo Tc Ru Rh Pd Ag Cd In Sn Sb Te I Xe Cs Ba La Ce Pr Nd Pm Sm Eu Gd Tb Dy Ho Er Tm "
               "Yb Lu Hf Ta W Re Os Ir Pt Au Hg Tl Pb Bi Po At Rn Fr Ra Ac Th Pa U Np Pu Am Cm".split())
SYM = re.compile(r"([A-Z][a-z]?)(\d+(?:\.\d+)?)?")
TOKEN = re.compile(r"(?<![A-Za-z0-9])(?:[A-Z][a-z]?\d*(?:\.\d+)?){2,}(?![A-Za-z0-9])")

def formulas(text):
    out = set()
    for tok in TOKEN.findall(text):
        parts = SYM.findall(tok)
        if "".join(a + b for a, b in parts) == tok and len(parts) >= 2 and all(a in ELEMENTS for a, _ in parts):
            out.add(tok)
    return out
