"""MAT-LOAD-1c, step 5 (groups only): fix the groups for each property and write the groups file.

Usage: python -I build.py DATA_DIR
Writes `groups_<property>.json`: the grouping feature, the digest, and each group's row ids.
The draw is a separate step, run only after this file is committed.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "harness"))
from organum_harness import core  # noqa: E402

for p in ("band_gap", "formation_energy", "magnetic_moment"):
    data = Path(sys.argv[1])
    rows = [core.Row.from_dict(d) for d in json.loads((data / f"rows_{p}.json").read_text())]
    g = core.fix_groups(rows, ["system"])
    assert all(len(v) >= 25 for v in g.members.values())
    (data / f"groups_{p}.json").write_text(json.dumps(
        {"by": list(g.by), "digest": g.digest, "members": g.members}, separators=(",", ":")) + "\n")
    print(p, len(g.members), "groups", g.digest[:12], "smallest", min(map(len, g.members.values())),
          "largest", max(map(len, g.members.values())))
