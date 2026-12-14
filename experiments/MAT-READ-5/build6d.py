"""MAT-READ-6d steps 2-3, code only: the spec, and 6b's prompts with that spec and the new core file. No model call.

  python3 -u build6d.py
Writes experiments/MAT-READ-5/task6d.md and ~/organum-data/mat-read-5/6d/prompts.json. The library L0, the reference lists, the
paper texts, the sections and the reply format are 6b's, byte for byte."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6d"
ADDED = ("First list the entities the section talks about (each material, sample, system or group), once each, with what identifies it; "
         "every observation refers to one of them. Each value takes one of the shapes the core provides, and each relation one of its "
         "relation kinds.")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    spec6b = (HERE / "task6b.md").read_text().rstrip()
    rule1 = next(ln for ln in spec6b.splitlines() if ln.startswith("1. "))
    spec6d = spec6b.replace(rule1, rule1 + "\n" + ADDED)
    (HERE / "task6d.md").write_text(spec6d + "\n")
    core = "-- file Core/Entity.lean\n" + (HERE.parents[1] / "Organum" / "Core" / "Entity.lean").read_text().rstrip() + "\n\n"
    mark = "-- file Materials/Units.lean"
    prompts = json.loads((DATA / "6b" / "prompts.json").read_text())
    for x in prompts:
        assert x["head"].count(spec6b) == 1 and x["head"].count(mark) == 1
        x["head"] = x["head"].replace(spec6b, spec6d).replace(mark, core + mark)
    (OUT / "prompts.json").write_text(json.dumps(prompts, ensure_ascii=False))
    print(len(prompts), "sections; constant part chars", sorted({len(x["head"]) for x in prompts}), "| core file chars", len(core))


if __name__ == "__main__":
    main()
