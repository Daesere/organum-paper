"""Pack what the audit page needs, and nothing that shows an outcome, into one folder to push or send.

  python3 export.py --run ~/organum-data/reader/fig1b --set set --out export --lock-commit C1 --claims-commit C2

After build.py and pdfs.py. Writes (the format the audit page's builder reads):
  export/set/            set.json, items.json, examples.json, parts.json, second.json, pdfs.json as written, plus
                         sources.json  {id: {text_sha256, raw_sha256, url, tier, hash_ok}} (hashes checked here) and
                         export.json   {run, lock_commit, claims_commit, protocol_sha256, made, items, second_items,
                                        papers, pdf_missing, pdf_too_big}
  export/set-second/     the second auditor's set folder, as written
  export/papers/<id>/    source.json and text.txt (the text the reader and the judges had) of each audited paper only
  export/pdf/<id>.pdf    the v1 PDF from pdfs.py (left out, and named in export.json, if over 95 MB)
No judge file, result.json, manifest, report, Lean file, accepted/ or library file is copied: every file is checked
against that list and nothing is written if one is not on it. Prints only counts, and for a paper whose
hashes fail, its id and which check failed (never any content).
"""
import argparse
import datetime
import hashlib
import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ALLOWED = re.compile(r"^set/(set|items|examples|parts|second|pdfs|sources|export)\.json$"
                     r"|^set-second/(set|items|examples|parts)\.json$"
                     r"|^papers/[A-Za-z]\w*/(source\.json|text\.txt)$|^pdf/[A-Za-z]\w*\.pdf$")
BIG = 95_000_000


def sha(b):
    return hashlib.sha256(b).hexdigest()


def items(folder):
    f = folder / "items.json"
    return json.loads(f.read_text()) if f.exists() else []


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--set", default="set")
    ap.add_argument("--out", default="export")
    ap.add_argument("--lock-commit", required=True)
    ap.add_argument("--claims-commit", required=True)
    a = ap.parse_args()
    run, sets, out = Path(a.run).expanduser(), Path(a.set), Path(a.out)
    second = Path(str(sets) + "-second")
    if out.exists():
        sys.exit(f"{out} exists: remove it first")
    tmp = out.with_name(out.name + ".partial")
    shutil.rmtree(tmp, ignore_errors=True)
    for src, name in ((sets, "set"), (second, "set-second")):
        (tmp / name).mkdir(parents=True)
        for f in src.glob("*.json"):
            if ALLOWED.match(f"{name}/{f.name}"):
                shutil.copy(f, tmp / name / f.name)
    one, two = items(sets), items(second)
    pids = sorted({i["key"].split(":")[0] for i in one + two})
    sources, missing, big, newlines = {}, [], [], []
    for pid in pids:
        d = run / "papers" / pid
        src = json.loads((d / "source.json").read_text())
        lean = (d / f"{pid}.lean").read_text()
        text_h = re.search(r'source := "sha256:([0-9a-f]{64})"', lean)[1]
        failed = []
        lake_text, lake_raw = run / "lake" / text_h, run / "lake" / src["raw_sha256"]
        text = lake_text.read_bytes() if lake_text.exists() else b""
        if not lake_text.exists() or sha(text) != text_h:
            failed.append("lake text does not match the hash in the Lean intake")
        if not lake_raw.exists() or sha(lake_raw.read_bytes()) != src["raw_sha256"]:
            failed.append("lake raw e-print does not match raw_sha256 in source.json")
        tf = d / "text.txt"
        if tf.read_bytes() != text:
            # read.py hands the reader and the judges tf.read_text(), which turns \r\n and \r into \n, and
            # stores and hashes that text; the bytes on disk can still hold the \r. Same text the reader saw:
            if tf.read_text().encode() == text:
                newlines.append(pid)
            else:
                failed.append("text.txt differs from the lake text beyond line endings")
        for why in failed:
            print(f"{pid}: {why}")
        ok = not failed
        sources[pid] = {"text_sha256": text_h, "raw_sha256": src["raw_sha256"], "url": src.get("url"),
                        "tier": src.get("tier"), "hash_ok": ok}
        (tmp / "papers" / pid).mkdir(parents=True)
        shutil.copy(d / "source.json", tmp / "papers" / pid / "source.json")
        (tmp / "papers" / pid / "text.txt").write_bytes(text)
        p = run / "pdf" / f"{pid}.pdf"
        if not p.exists():
            missing.append(pid)
        elif p.stat().st_size > BIG:
            big.append(pid)
        else:
            (tmp / "pdf").mkdir(exist_ok=True)
            shutil.copy(p, tmp / "pdf" / p.name)
    m = json.loads((run / "manifest.json").read_text())
    (tmp / "set" / "sources.json").write_text(json.dumps(sources, indent=1) + "\n")
    (tmp / "set" / "export.json").write_text(json.dumps({
        "run": run.name, "lock_commit": a.lock_commit, "claims_commit": a.claims_commit,
        "lock_sha256": (m.get("lock") or {}).get("sha256"),
        "protocol_sha256": sha((HERE / "protocol.md").read_bytes()),
        "made": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
        "items": len(one), "second_items": len(two), "papers": len(pids),
        "pdf_missing": missing, "pdf_too_big": big,
        "text_txt_line_endings_only": newlines}, indent=1) + "\n")
    files = sorted(f for f in tmp.rglob("*") if f.is_file())
    bad = [f for f in files if not ALLOWED.match(f.relative_to(tmp).as_posix())]
    if bad:
        shutil.rmtree(tmp)
        sys.exit(f"refused: {len(bad)} file(s) of a kind the page does not need; nothing written")
    tmp.rename(out)
    size = sum(f.stat().st_size for f in out.rglob("*") if f.is_file())
    print(f"{len(one)} items, {len(two)} for the second auditor, {len(pids)} papers, {len(files)} files, "
          f"{size / 1e6:.1f} MB -> {out}; hashes ok for {sum(s['hash_ok'] for s in sources.values())} of {len(pids)}; "
          f"PDFs missing {len(missing)}, too big {len(big)}; text.txt differs only in line endings for {len(newlines)}")
    if not all(s["hash_ok"] for s in sources.values()):
        sys.exit(1)


if __name__ == "__main__":
    main()
