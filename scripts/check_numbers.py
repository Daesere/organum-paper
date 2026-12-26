"""Checks that the numbers printed in the paper are the ones its theorems state.

    lake env lean --run scripts/Numbers.lean $(ls Results/*.lean | sed 's/.lean//;s#/#.#') > numbers.tsv
    python3 scripts/check_numbers.py numbers.tsv

scripts/numbers.txt holds the paper's sentences with each proved number replaced by its theorem. This fills
the numbers in and looks for the sentence in paper/. It also fails on any axiom beyond Lean's three, and lists
the number theorems that no sentence uses.

A line "@ file path {theorem}" is for a chart: the value at that path in a data file under paper/ must round to
the theorem's number. "x100" before the theorem compares it in percent.
"""
import glob, json, re, sys
from decimal import Decimal
from pathlib import Path

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
marks = re.compile(r"\s*\\lm\{[A-Z]\}\{[^}]*\}")          # a mark may stand inside a listed sentence
flat = lambda s: re.sub(r"\s+", " ", marks.sub("", s))

numbers, bad = {}, []
for line in open(sys.argv[1], encoding="utf-8"):
    mod, name, axs, found = line.rstrip("\n").split("\t")
    extra = set(filter(None, axs.split(","))) - ALLOWED
    if extra:
        bad.append(f"{name}: axioms {sorted(extra)}")
    if re.fullmatch(r"[-+]?[\d.,]+(\|[-+]?[\d.,]+)*", found) and ".sizeOf_spec" not in name and ".eq_" not in name:
        numbers[name.split(".")[-1]] = found.split("|")

paper = " ".join(flat(Path(f).read_text(encoding="utf-8")) for f in sorted(glob.glob("paper/**/*.tex", recursive=True)))
used, places = set(), 0


def fill(line):
    def one(m):
        absolute, name, k = m[1] == "|", m[2], int(m[3] or 1)
        value = numbers[name][k - 1]
        used.add(name)
        sign, digits = (value[0], value[1:]) if value[0] in "+-" else ("", value)
        before = line[m.start() - 1] if m.start() else ""
        if not absolute and (before if before in "+-" else "") != sign:
            raise ValueError(f"{name} is {value}: write its sign in the line, or {{|{name}|}} if the paper leaves it out")
        return digits
    return re.sub(r"\{(\|?)([A-Za-z]\w*)(?:\.(\d+))?\|?\}", one, line)


for line in Path(__file__).with_name("numbers.txt").read_text(encoding="utf-8").splitlines():
    known, line = line.startswith("! "), line.removeprefix("! ")
    if not line or line.startswith("#"):
        continue
    try:
        text = flat(fill(marks.sub("", line)))
    except (KeyError, IndexError, ValueError) as e:
        bad.append(f"numbers.txt: {e if isinstance(e, ValueError) else f'no number for {e}'} in: {line[:90]}")
        continue
    places += len(re.findall(r"\{\|?[A-Za-z]", line))
    if line.startswith("@ "):
        _, name, path, *percent, want = text.split(" ")
        value = json.loads(Path("paper", name).read_text(encoding="utf-8"))
        for key in path.split("."):
            value = value[int(key) if isinstance(value, list) else key]
        value = Decimal(repr(value)) * (100 if percent == ["x100"] else 1)
        if abs(value - Decimal(want)) > Decimal(1).scaleb(Decimal(want).as_tuple().exponent) / 2:
            bad.append(f"{name} has {value} at {path}, the theorem gives {want}")
        continue
    if known and text in paper:
        bad.append(f"no longer a difference, take the \"! \" off: {text}")
    elif known:
        print(f"known difference, the theorems give: {text}")
    elif text not in paper:
        bad.append(f"not in the paper: {text}")

unused = sorted(set(numbers) - used)
print(f"{len(used)} theorems checked at {places} places in the paper")
print(f"{len(unused)} number theorems not printed in a listed sentence: {', '.join(unused)}")
print("\n".join(bad))
sys.exit(1 if bad else 0)
