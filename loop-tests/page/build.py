"""Builds Thomas's part of the loop tests as one HTML file that works without internet: `start.sh person` without a server.

  python3 build.py OUT.html

The questions, the source tables, the choices and their order come from the locked records.py and kinds.py. Our own values
are in the file, but scrambled, so that nobody reads them by accident. The page shows them only after every box is filled
and the person has fixed the answers. take.py turns the exported answers into the files that `start.sh finish` reads."""
import base64
import json
import random
import sys
from decimal import Decimal
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "benchmarks/loop"))
import kinds     # noqa: E402
import records   # noqa: E402
import table     # noqa: E402
from records import ARM, CANT, COMP, FIELDS, NOT_POSTED, PAIR, SOURCES, read   # noqa: E402


def scramble(value):
    """Not secret, only unreadable at a glance: every byte is changed by its place, then written as base64."""
    raw = json.dumps(value, ensure_ascii=False).encode()
    return base64.b64encode(bytes(b ^ (i * 7 + 91) % 256 for i, b in enumerate(raw))).decode()


def plain(v):
    return v if v is None or isinstance(v, (bool, str)) else format(Decimal(str(v)), "f")


def trials(rs):
    out = []
    for n in sorted({r["trial"] for r in rs}):
        t, mine, groups = read(SOURCES / f"{n}.json"), [r for r in rs if r["trial"] == n], []
        for comp in dict.fromkeys(r["comparator"] for r in mine):
            groups.append({"name": f"Comparison group: {comp}", "boxes": [[f"{n}|{comp}|comp|{f}", q, k] for f, q, k in COMP]})
            groups += [{"name": f"Group: {r['arm']}", "boxes": [[f"{n}|{r['arm']}|arm|{f}", q, k] for f, q, k in ARM] + [[f"{n}|{r['arm']}|pair|{f}", q, k] for f, q, k in PAIR]}
                       for r in mine if r["comparator"] == comp]
        out.append({"id": n, "title": t["title"], "source": records.source_page(t), "groups": groups})
    return out


def data(path, files, kind):
    return f"data:{kind};base64," + base64.b64encode(kinds.get(path, files).read_bytes()).decode()


def differences():
    """The items of kinds.judge, with its order of the two answers."""
    d, items, articles = kinds.drawn(), [], {}
    rng = random.Random(d["seed"] + 1)
    for t, r, f, e in kinds.disputes():
        two = [str(r[f]), str(e)]
        rng.shuffle(two)
        x = {"key": f"{t}|{r['id']}|{f}", "two": two, "ask": {"platelets": "How many platelets?", "white": "How many white cells?", "sound": "Which sound?", "said": ""}[f]}
        if t == "pictures":
            x["picture"] = data(f"{kinds.BCCD}JPEGImages/{r['id']}.jpg", d["files"], "image/jpeg")
        elif t == "clips":
            x["sound"] = data(f"{kinds.ESC}audio/{r['id']}", d["files"], "audio/wav")
        else:
            x.update(outcome=r["outcome"], treatment=r["treatment"], comparison=r["comparison"], article=str(r["paper"]))
            articles[x["article"]] = kinds.get(f"{kinds.EI}txt_files/{r['paper']}.txt", d["files"]).read_text(encoding="utf-8")
        items.append(x)
    return items, articles


def build():
    rs = records.rows()
    items, articles = differences()
    ours = [{"id": r["id"], "trial": r["trial"], "arm": r["arm"], "comparator": r["comparator"], **{f: plain(r[f]) for f in FIELDS}} for r in rs]
    value = {"trials": trials(rs), "items": items, "articles": articles, "fields": FIELDS, "sounds": sorted({x for g in kinds.drawn()["groups"].values() for x in g}), "cant": CANT, "notPosted": NOT_POSTED, "ours": scramble({"rows": ours, "alias": table.ALIAS})}
    text = json.dumps(value, ensure_ascii=False).replace("<", "\\u003c")
    return (HERE / "page.html").read_text(encoding="utf-8").replace("__DATA__", text)


if __name__ == "__main__":
    page = build()
    Path(sys.argv[1]).write_text(page, encoding="utf-8")
    print(f"{sys.argv[1]}: {len(page.encode()) / 1e6:.1f} MB")
