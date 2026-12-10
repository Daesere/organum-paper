"""MAT-READ-0 step 4: smoke test of the model caller on two papers. The instruction below only
checks that the call sees both inputs; it is NOT the formalisation prompt (not chosen yet).

Usage: python3 -I smoke.py PAPER.txt PAPER.txt   (needs `anthropic`, ANTHROPIC_API_KEY)
Writes smoke.json: the model's reply and the token counts for each call."""
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
from organum_harness import reader  # noqa: E402

INSTRUCTION = ("This is a connectivity check, not a task. Reply in at most three lines: (1) the title of "
               "the paper as it appears in the paper text, (2) the name of the first `def` in the library "
               "text, (3) the word OK.")
lib = reader.public_library(ROOT)
out = []
for p in sys.argv[1:]:
    r = reader.read_paper(INSTRUCTION, Path(p).read_text(), lib, max_tokens=200)
    out.append({"paper": Path(p).stem, **r}); print(out[-1], flush=True)
Path("smoke.json").write_text(json.dumps(out, indent=1) + "\n")
