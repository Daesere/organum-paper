"""MAT-READ-1 step 2: the texts of papers 13 to 32 of the MAT-READ-0 order, into DATA/papers/<id>.txt.
Papers 13 and 14 are copied from the MAT-READ-0 smoke test's directory (same fetch code).
Usage: python3 -I fetch.py ORDER_JSON DATA_DIR OLD_PAPERS_DIR   (needs pypdf, requests)"""
import json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "MAT-READ-0"))
import corpus  # noqa: E402

order = [e for e in json.loads(Path(sys.argv[1]).read_text()) if 13 <= e["rank"] <= 32]
assert [e["kind"] for e in order] == ["paper"] * 20
out = Path(sys.argv[2]) / "papers"; out.mkdir(parents=True, exist_ok=True)
old = Path(sys.argv[3])
for e in order:
    f = out / f"{e['key']}.txt"
    if f.exists():
        continue
    if False:
        pass
    elif (old / f.name).exists():
        shutil.copy(old / f.name, f)
    else:
        f.write_text(corpus.pdf_text(e["key"]))
    print(e["rank"], e["key"], f.stat().st_size, flush=True)

# every saved text starts with a header: arXiv id, title, submission date (added once)
for e in order:
    f = out / f"{e['key']}.txt"; t = f.read_text()
    if not t.startswith("arXiv: "):
        f.write_text(f"arXiv: {e['key']}\nTitle: {e['title']}\nSubmitted: {e['date']}\n\n" + t)
