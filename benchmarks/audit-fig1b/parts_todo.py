"""List the theorem parts the audit page cannot read by rule, so each gets a plain reading before offline.py.

  python3 parts_todo.py set [set-second]

For every item in each set folder, runs the Fig. 1 audit's parts.read with the readings already in <set>/parts.json and
writes <set>/parts-todo.json {key: {part's Lean: ""}} for the parts still without one. Fill each "" with what the part
states, in plain words, from the Lean alone (its records, fields and docstrings), as audit-fig1/set/parts.json does, then
merge the file into parts.json. The readings say what the theorem states, never whether it matches the paper; whoever
writes them sees only the set folder, which holds no verdict. Exit 1 while any part is unread.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "audit-fig1"))
import parts     # noqa: E402


def todo(item, by_hand):
    have, need = dict(by_hand), {}
    while True:
        try:
            parts.read(item, have)
            return need
        except KeyError as e:
            p = e.args[0]
            need[p] = ""
            have[p] = "?"           # stand-in so the next part is reached


def main():
    left = 0
    for folder in map(Path, sys.argv[1:] or [str(HERE / "set")]):
        f = folder / "parts.json"
        done = json.loads(f.read_text()) if f.exists() else {}
        out = {}
        for i in json.loads((folder / "items.json").read_text()):
            need = todo(i, done.get(i["key"], {}))
            if need:
                out[i["key"]] = need
        n = sum(map(len, out.values()))
        left += n
        (folder / "parts-todo.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
        print(f"{folder}: {n} parts in {len(out)} items need a reading -> {folder / 'parts-todo.json'}")
    sys.exit(1 if left else 0)


if __name__ == "__main__":
    main()
