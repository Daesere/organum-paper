"""Cost and progress of the run. Reads only sizes, prices and how far each task is; prints no verdict and no count of who accepted what."""
import json, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parent.parent / "corrections"))
import adversary as A  # noqa: E402

load = lambda d: [json.loads(f.read_text()) for f in sorted(Path(d).glob("tasks/*.json"))]
billed = lambda s: sum(a["usage"].get("cost") or 0 for c in s["cells"].values() for a in c)
S = load(HERE / "deepseek-v4-pro")
full = [s for s in S if A.done(s)]
price, now = sum(map(billed, load("/tmp/organum-adversary-price-deepseek"))), sum(map(billed, S))
print(f"tasks finished {len(full)} of {A.N_TASKS}, started and not finished {len(S) - len(full)}")
print(f"OpenRouter so far: run ${now:.2f}, price check before it ${price:.2f}, together ${now + price:.2f}")
if full:
    each = sum(map(billed, full)) / len(full)
    print(f"a finished task cost ${each:.2f} on average; all {A.N_TASKS} at that price: ${each * A.N_TASKS:.0f} (the cap is ${A.CAP:g})")
