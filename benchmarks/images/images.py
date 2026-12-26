"""The image demonstration (LOCK.md): draw MNIST test images, have models read them, and put images, labels and
answers into Lean, which counts what was right and bounds each reader's error rate.

  images.py smoke              both models on 3 TRAINING images, never scored (before the lock)
  images.py draw               300 test images, from the operating system's randomness; once
  images.py read MODEL         one call per drawn image; goes on where it stopped
  images.py lean               writes Images/*.lean from the draw and the saved answers
  images.py check              compares every record in Images/*.lean with the MNIST files and the saved answers
  images.py report             prints the table
  images.py rehearse DIR       draw + made-up answers on TRAINING images, Lean files in DIR (no model)
"""
import base64
import concurrent.futures as cf
import gzip
import hashlib
import json
import os
import pathlib
import re
import secrets
import struct
import subprocess
import sys
import tempfile
import threading
import urllib.request
import zlib

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE.parent / "reader"))
import llm  # noqa: E402

DATA = pathlib.Path(os.environ.get("MNIST_DIR", pathlib.Path.home() / "organum-data" / "mnist"))
URL = "https://ossci-datasets.s3.amazonaws.com/mnist/"
FILES = {("train", "x"): ("train-images-idx3-ubyte.gz", "440fcabf73cc546fa21475e81ea370265605f56be210a4024d2ca8f203523609"),
         ("train", "y"): ("train-labels-idx1-ubyte.gz", "3552534a0a558bbed6aed32b30c495cca23d567ec52cac8be1a0730e8010255c"),
         ("test", "x"): ("t10k-images-idx3-ubyte.gz", "8d422c7b0a1c1c79245a5bcf07fe86e33eeafee792b84584aec276f5a2dbc4e6"),
         ("test", "y"): ("t10k-labels-idx1-ubyte.gz", "f7ae60f92e00ec6debd23a6088c31dbd2371eca3ffa0defaefb259924204aec6")}
SIDE, N, PARTS, SCALE = 28, 300, 4, 10
MODELS = {"haiku": "claude-haiku-5-5", "opus": "claude-opus-5-5"}
EFFORT, WORKERS, TRIES, CAP = "low", 4, 3, 10.0
SYSTEM = "You read images of handwritten digits."
ASK = "The image shows one handwritten digit, 0 to 9. Which digit is it? Answer with the digit only."


# --- images -----------------------------------------------------------------------------------------------------------

def raw(split, kind):
    name, sha = FILES[split, kind]
    p = DATA / name
    if not p.exists():
        DATA.mkdir(parents=True, exist_ok=True)
        body = urllib.request.urlopen(URL + name, timeout=120).read()
        tmp = p.with_suffix(".part")
        tmp.write_bytes(body)
        tmp.rename(p)
    body = p.read_bytes()
    if hashlib.sha256(body).hexdigest() != sha:
        sys.exit(f"{p} is not the file named in LOCK.md")
    return gzip.decompress(body)


def load(split):
    """(images as 784 bytes each, labels)"""
    x, y = raw(split, "x"), raw(split, "y")
    magic, n, r, c = struct.unpack(">4I", x[:16])
    assert (magic, r, c) == (2051, SIDE, SIDE) and struct.unpack(">2I", y[:8]) == (2049, n)
    k = SIDE * SIDE
    return [x[16 + i * k:16 + (i + 1) * k] for i in range(n)], list(y[8:])


def png(pixels):
    """The image as the models get it: each pixel a 10 by 10 block, nothing else changed."""
    rows = [bytes(v for v in pixels[r * SIDE:(r + 1) * SIDE] for _ in range(SCALE)) for r in range(SIDE)]
    body = b"".join(b"\0" + row for row in rows for _ in range(SCALE))

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    side = SIDE * SCALE
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">2I5B", side, side, 8, 0, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(body, 9)) + chunk(b"IEND", b""))


# --- model calls ------------------------------------------------------------------------------------------------------

def message(pixels):
    return {"type": "user", "message": {"role": "user", "content": [
        {"type": "image", "source": {"type": "base64", "media_type": "image/png",
                                     "data": base64.b64encode(png(pixels)).decode()}},
        {"type": "text", "text": ASK}]}}


def ask(client, model, pixels):
    """One call. llm.py sends text only, so this sends the image as a stream-json message with the same clean settings.
    Returns (reply, usage). A refusal is an answer without a digit."""
    if client.stop.is_set():
        raise llm.UsageLimit("usage limit already reached in this run")
    with tempfile.TemporaryDirectory() as cwd, tempfile.TemporaryDirectory() as sd:
        sf = os.path.join(sd, "system.txt")
        pathlib.Path(sf).write_text(SYSTEM)
        r = subprocess.run([client.exe, "-p", "--model", model, "--effort", EFFORT, "--tools", "",
                            "--system-prompt-file", sf, "--input-format", "stream-json", "--output-format", "stream-json",
                            "--verbose", "--no-session-persistence", "--setting-sources", "", "--strict-mcp-config"],
                           input=json.dumps(message(pixels)) + "\n", cwd=cwd, env=client.env, capture_output=True,
                           text=True, timeout=600)
    end = None
    for line in r.stdout.splitlines():
        try:
            j = json.loads(line)
        except ValueError:
            continue
        if isinstance(j, dict) and j.get("type") == "result":
            end = j
    text = (end or {}).get("result") or ""
    if (end is None or end.get("is_error") or not text) and llm.LIMIT.search((text + r.stdout[-2000:] + r.stderr)):
        client.stop.set()
        raise llm.UsageLimit((text or r.stderr or r.stdout)[-200:])
    refused = end is not None and end.get("stop_reason") == "refusal"
    if end is None or (not refused and (end.get("is_error") or not text)):
        raise RuntimeError(f"no answer (exit {r.returncode}): {(json.dumps(end) if end else r.stderr or r.stdout)[:300]}")
    u = end.get("usage") or {}
    use = {k: u.get(k, 0) or 0 for k in llm.USAGE}
    use["served_model"] = sorted(end.get("modelUsage") or {})
    return ("" if refused else text), {**use, "refused": refused}


def answers(key, d=None):
    p = (d or HERE / "results") / f"{key}.jsonl"
    return {r["i"]: r for r in map(json.loads, open(p, encoding="utf-8"))} if p.exists() else {}


def read(key):
    model, d = MODELS[key], HERE / "results"
    f = d / f"{key}.jsonl"
    if f.exists() and not f.read_bytes().endswith(b"\n"):        # a line cut by a crash: that image is asked again
        f.write_bytes(f.read_bytes()[:f.read_bytes().rfind(b"\n") + 1])
    todo = sorted(set(json.load(open(d / "draw.json"))["drawn"]) - set(answers(key)))
    x, _ = load("test")
    client = llm.LLM("sub", EFFORT)
    lock, spent, failed = threading.Lock(), [sum(llm.usd(model, r) for r in answers(key).values())], []

    def one(i):
        for t in range(TRIES):
            if client.stop.is_set() or spent[0] > CAP:
                return
            try:
                reply, use = ask(client, model, x[i])
                break
            except llm.UsageLimit as e:
                print("usage limit:", e)
                return
            except (RuntimeError, subprocess.TimeoutExpired) as e:
                err = str(e)[:200]
        else:
            failed.append(i)
            print(f"image {i}: {err}")
            return
        with lock, open(d / f"{key}.jsonl", "a", encoding="utf-8") as f:
            spent[0] += llm.usd(model, use)
            f.write(json.dumps({"i": i, "reply": reply, "model": model, "client": client.version, **use}) + "\n")
    with cf.ThreadPoolExecutor(WORKERS) as ex:
        list(ex.map(one, todo))
    left = len(set(json.load(open(d / "draw.json"))["drawn"]) - set(answers(key)))
    print(f"{key}: {left} images without an answer, ${spent[0]:.2f} at list price")
    if left:
        sys.exit("not finished: run the same command again" if spent[0] <= CAP else f"over the ${CAP:.0f} cap: stop and report")


def smoke():
    x, y = load("train")
    client = llm.LLM("sub", EFFORT)
    for key, model in MODELS.items():
        for i in (59997, 59998, 59999):
            reply, use = ask(client, model, x[i])
            print(f"{key}: label {y[i]}, answer {reply!r}, ${llm.usd(model, use):.4f}, served by {use['served_model']}")


def draw():
    d = HERE / "results"
    d.mkdir(exist_ok=True)
    if (d / "draw.json").exists():
        sys.exit("already drawn")
    json.dump({"drawn": [secrets.randbelow(10000) for _ in range(N)]}, open(d / "draw.json", "w"))
    print(f"{N} test images drawn")


# --- Lean -------------------------------------------------------------------------------------------------------------

def lean_str(s):
    esc = {"\\": "\\\\", '"': '\\"', "\n": "\\n", "\t": "\\t", "\r": "\\r"}
    return '"' + "".join(esc.get(c) or (f"\\x{ord(c):02x}" if ord(c) < 32 or ord(c) == 127 else c) for c in s) + '"'


def digit_in(reply):
    ds = re.findall("[0-9]", reply)
    return int(ds[0]) if len(ds) == 1 else None


def linear(m, pixels):
    s = [sum(p * w for p, w in zip(pixels, bytes.fromhex(ws))) + b for ws, b in zip(m["weights"], m["consts"])]
    return s.index(max(s))


def tail(g, h, n, k):
    """tailNum of Lewis2026.lean: g passing, h failing, n draws, at least k passes."""
    import math
    return sum(math.comb(n, j) * g ** j * h ** (n - j) for j in range(k, n + 1))


def lower(n, k):
    """largest b with ExactLowerAbove n k b 1000"""
    return max(b for b in range(1001) if tail(b, 1000 - b, n, k) * 40 <= 1000 ** n)


def head(name, doc, imports):
    return ("".join(f"import {i}\n" for i in imports) + f"\n/-!\n# Images.{name}\n\n{doc}\nWritten by benchmarks/images/"
            "images.py; do not edit.\n-/\n\nnamespace Organum.Images\nopen Organum Organum.Lewis2026\n\n")


def intake(name, doc, source, route, day):
    return (f"/-- {doc} -/\ndef {name} : Intake :=\n  {{ source := {lean_str(source)}, entered := \"{day}\",\n"
            f"    route := {lean_str(route)}, submitter := \"Daesere\" }}\n\n")


def side_by_side(xs):
    return sum(v << (32 * i) for i, v in enumerate(xs))


def model_lean(day):
    m = json.load(open(HERE / "model.json"))
    sha = hashlib.sha256((HERE / "model.json").read_bytes()).hexdigest()
    columns = [bytes.fromhex(w) for w in m["weights"]]
    assert all(sum(255 * v for v in c) + b < 2 ** 32 for c, b in zip(columns, m["consts"]))      # no field overflows
    ws = ",\n    ".join(hex(side_by_side(ws)) for ws in zip(*columns))
    return (head("Model", "The linear classifier, fitted outside Lean on 55,000 MNIST training images.", ["Images.Words"])
            + intake("modelIntake", "how the classifier's weights came in.", f"sha256:{sha}",
                     "output: benchmarks/images/train.py", day)
            + "/-- the classifier's weights and constants. How they were found does not matter to any claim. -/\n"
            f"def linearModel : Record Linear :=\n  {{ value := {{ consts := {hex(side_by_side(m['consts']))}, weights := [\n    {ws}] }},"
            "\n    intake := modelIntake }\n\nend Organum.Images\n")


def lean(out=None, d=None, split="test", day=None):
    """Writes the records and the claims. The counts are worked out here only to state them; Lean proves them."""
    out, d = pathlib.Path(out or ROOT / "Images"), pathlib.Path(d or HERE / "results")
    drawn = json.load(open(d / "draw.json"))["drawn"]
    day = day or __import__("datetime").datetime.now(__import__("datetime").timezone.utc).strftime("%Y-%m-%d")
    x, y = load(split)
    m = json.load(open(HERE / "model.json"))
    got = {k: answers(k, d) for k in MODELS}
    assert all(set(drawn) <= set(g) for g in got.values()), "some drawn images have no answer"
    size = (N + PARTS - 1) // PARTS
    parts = [drawn[i:i + size] for i in range(0, N, size)]
    (out / "Model.lean").write_text(model_lean(day), encoding="utf-8")
    fx, fy = FILES[split, "x"], FILES[split, "y"]
    s = head("Images", "Every drawn MNIST image with its label. An image drawn twice is recorded once.", ["Images.Words"])
    s += intake("imagesIntake", "how the images came in.", f"sha256:{fx[1]}", f"fetch:{URL}{fx[0]}", day)
    s += intake("labelsIntake", "how the labels came in.", f"sha256:{fy[1]}", f"fetch:{URL}{fy[0]}", day)
    for i in sorted(set(drawn)):
        s += (f"/-- {split} image {i}. -/\ndef image{i} : Record Image :=\n  {{ value := {{ rows := 28, cols := 28, bytes := "
              f"{hex(int.from_bytes(x[i], 'little'))} }},\n    intake := imagesIntake }}\n\n"
              f"/-- the label of {split} image {i}. -/\ndef label{i} : Record Nat := {{ value := {y[i]}, intake := labelsIntake }}\n\n")
    for p, part in enumerate(parts):
        s += f"/-- the draws of part {p + 1}, in order. -/\ndef drawn{p} : List Case := [" + ", ".join(
            f"⟨image{i}, label{i}⟩" for i in part) + "]\n\n"
    s += "/-- the drawn cases, in order. -/\ndef drawn : List Case := " + " ++ ".join(f"drawn{p}" for p in range(len(parts)))
    (out / "Images.lean").write_text(s + "\n\nend Organum.Images\n", encoding="utf-8")

    s = head("Readings", "What the models answered when they were shown the drawn images, once per image.", ["Images.Images"])
    for k, g in got.items():
        sha = hashlib.sha256((d / f"{k}.jsonl").read_bytes()).hexdigest()
        s += intake(f"{k}Intake", f"how the answers of {MODELS[k]} came in.", f"sha256:{sha}",
                    f"output: {MODELS[k]} (claude CLI), benchmarks/images/images.py; Lean did not run the model", day)
        for i in sorted(set(drawn)):
            s += (f"/-- {MODELS[k]} on {split} image {i}. -/\ndef {k}{i} : Record Reading := {{ value := ⟨image{i}, "
                  f"{lean_str(g[i]['reply'])}⟩, intake := {k}Intake }}\n")
        s += f"\n/-- the answers of {MODELS[k]}, in the order of the draw. -/\ndef {k}Readings : List (Record Reading) := [" + ", ".join(
            f"{k}{i}" for i in drawn) + "]\n\n"
    (out / "Readings.lean").write_text(s + "end Organum.Images\n", encoding="utf-8")

    lin = [[linear(m, x[i]) == y[i] for i in part] for part in parts]
    for p, part in enumerate(parts):
        s = head(f"Linear{p}", f"Lean runs the classifier on the pixels of part {p + 1} of the draws.", ["Images.Model", "Images.Images"])
        s += (f"/-- the classifier is right on {sum(lin[p])} of these {len(part)} draws. -/\ntheorem linear_right{p} : "
              f"drawn{p}.countP linearModel.value.right = {sum(lin[p])} := by decide +kernel\n\nend Organum.Images\n")
        (out / f"Linear{p}.lean").write_text(s, encoding="utf-8")

    s = head("Claims", "The counts and the bounds. Each bound is the paper's exact one-sided 97.5% bound: if a reader were right on\n"
             "no more than that share of the frame, at most 1/40 of all draws of this size would show so many right.",
             ["Images.Readings"] + [f"Images.Linear{p}" for p in range(len(parts))])
    s += f"/-- {N} images were drawn. -/\ntheorem drawn_length : drawn.length = {N} := by decide +kernel\n\n"
    row = {}
    for k in MODELS:
        c = sum(digit_in(got[k][i]["reply"]) == y[i] for i in drawn)
        un = sum(digit_in(got[k][i]["reply"]) is None for i in drawn)
        row[k] = (c, lower(N, c), un)
        s += (f"/-- {MODELS[k]} was right on {c} of the {N} draws. -/\ntheorem {k}_right : rightCount drawn {k}Readings = {c} := by\n"
              f"  decide +kernel\n\n/-- {un} of its answers gave no single digit; they count as wrong. -/\ntheorem {k}_unreadable : "
              f"unreadable {k}Readings = {un} := by decide +kernel\n\n")
    c = sum(map(sum, lin))
    row["linear"] = (c, lower(N, c), 0)
    s += (f"/-- the classifier was right on {c} of the {N} draws: a fact about the pixels, the labels and the weights. -/\n"
          f"theorem linear_right : drawn.countP linearModel.value.right = {c} := by\n  simp only [drawn, List.countP_append, "
          + ", ".join(f"linear_right{p}" for p in range(len(parts))) + "]\n\n")
    for k, (c, b, _) in row.items():
        s += (f"/-- {b / 10:.1f}% is the exact lower bound at {c} of {N}, and {(b + 1) / 10:.1f}% is not one. -/\ntheorem {k}_exact : "
              f"ExactLowerAbove {N} {c} {b} 1000 ∧ ¬ ExactLowerAbove {N} {c} {b + 1} 1000 := by\n  rw [exactLower_quick, exactLower_quick]; decide +kernel\n\n")
    for k in MODELS:
        c, b, _ = row[k]
        s += (f"/-- For any frame and any fixed reading of it that is right on at most {b / 10:.1f}% of it, at most 1/40 of the ordered\n"
              f"    draws of {N} show as many right as {MODELS[k]} got here. Read of the MNIST test set, from which these were drawn:\n"
              f"    the reader's error rate on it is below {(1000 - b) / 10:.1f}%, by a method that is wrong at most 1 time in 40. -/\n"
              f"theorem {k}_bound {{α : Type}} (frame : List α) (right : α → Bool)\n    (h : frame.countP right * 1000 ≤ {b} * frame.length) :\n"
              f"    (draws frame {N}).countP (fun s => decide (rightCount drawn {k}Readings ≤ s.countP right)) * 40 ≤\n"
              f"      (draws frame {N}).length := by\n  rw [{k}_right]; exact exact_confidence frame right {N} {c} {b} 1000 {k}_exact.1 h\n\n")
    c, b, _ = row["linear"]
    s += (f"/-- The same for the classifier, where being right is not recorded but worked out by Lean: for any frame of cases on\n"
          f"    which it is right on at most {b / 10:.1f}%, at most 1/40 of the draws show as many right as here. -/\n"
          f"theorem linear_bound (frame : List Case)\n    (h : frame.countP linearModel.value.right * 1000 ≤ {b} * frame.length) :\n"
          f"    (draws frame {N}).countP (fun s => decide\n      (drawn.countP linearModel.value.right ≤ s.countP linearModel.value.right)) * 40 ≤\n"
          f"      (draws frame {N}).length := by\n  rw [linear_right]; exact exact_confidence frame _ {N} {c} {b} 1000 linear_exact.1 h\n\n")
    (out / "Claims.lean").write_text(s + "end Organum.Images\n", encoding="utf-8")
    json.dump({k: {"right": c, "of": N, "error_at_most": (1000 - b) / 1000, "unreadable": u} for k, (c, b, u) in row.items()},
              open(d / "report.json", "w"), indent=1)


def check(out=None, d=None, split="test"):
    """Lean cannot see that a record differs from its source, so compare: reads the Lean text back and matches it with
    the MNIST files and the saved answers."""
    out, d = pathlib.Path(out or ROOT / "Images"), pathlib.Path(d or HERE / "results")
    x, y = load(split)
    drawn = json.load(open(d / "draw.json"))["drawn"]
    t = (out / "Images.lean").read_text(encoding="utf-8")
    im = {int(i): int(v, 16).to_bytes(784, "little") for i, v in
          re.findall(r"^def image(\d+) : Record Image :=\n  \{ value := \{ rows := 28, cols := 28, bytes := (0x[0-9a-f]+)", t, re.M)}
    lb = {int(i): int(v) for i, v in re.findall(r"^def label(\d+) : Record Nat := \{ value := (\d+)", t, re.M)}
    order = [(int(a), int(b)) for a, b in re.findall(r"⟨image(\d+), label(\d+)⟩", t)]
    bad = []
    if set(im) != set(drawn) or set(lb) != set(drawn) or order != [(i, i) for i in drawn]:
        bad.append("the drawn images are not the recorded ones")
    bad += [f"image {i} differs" for i in im if im[i] != x[i]] + [f"label {i} differs" for i in lb if lb[i] != y[i]]
    t, seen = (out / "Readings.lean").read_text(encoding="utf-8"), 0
    for k in MODELS:
        g = answers(k, d)
        rs = re.findall(rf"^def {k}(\d+) : Record Reading := \{{ value := ⟨image(\d+), (\".*\")⟩, intake", t, re.M)
        seen += len(rs)
        bad += [f"{k} on image {i} differs" for i, j, s in rs if i != j or s != lean_str(g[int(i)]["reply"])]
        if {int(i) for i, _, _ in rs} != set(drawn):
            bad.append(f"{k}: readings missing")
        names = re.search(rf"^def {k}Readings .*:= \[(.*)\]$", t, re.M).group(1).split(", ")
        if names != [f"{k}{i}" for i in drawn]:
            bad.append(f"{k}: readings out of order")
    print("\n".join(bad) or f"{len(im)} images, {len(lb)} labels and {seen} answers match their sources")
    sys.exit(bool(bad))


def report(d=None):
    d = pathlib.Path(d or HERE / "results")
    r = json.load(open(d / "report.json"))
    print("reader | right | error rate at most (97.5%, one-sided) | no single digit | $ at list price | served by")
    for k in ("haiku", "opus", "linear"):
        g = answers(k, d) if k in MODELS else {}
        cost = f"{sum(llm.usd(MODELS[k], a) for a in g.values()):.2f}" if g else "0"
        served = sorted({s for a in g.values() for s in a.get("served_model", [])})
        print(f"{k} | {r[k]['right']} of {N} | {r[k]['error_at_most']:.1%} | {r[k]['unreadable']} | {cost} | {', '.join(served) or 'Lean'}")


def rehearse(out):
    """The whole path without a model: training images that the classifier was not fitted on, and made-up answers."""
    import random
    out = pathlib.Path(out)
    d = out / "results"
    d.mkdir(parents=True, exist_ok=True)
    rng = random.Random(1)
    drawn = [rng.randrange(55000, 60000) for _ in range(N)]
    drawn[7] = drawn[3]                                      # an image drawn twice
    json.dump({"drawn": drawn}, open(d / "draw.json", "w"))
    _, y = load("train")
    odd = ["", "1 or 7", 'It is "seven"\\\n', "I can’t tell\x07"]
    for k, wrong in (("haiku", 9), ("opus", 2)):
        ids = sorted(set(drawn))
        miss = dict(zip(rng.sample(ids, wrong), odd + ["0123"] * 9)) if k == "haiku" else dict.fromkeys(rng.sample(ids, wrong))
        with open(d / f"{k}.jsonl", "w", encoding="utf-8") as f:
            for i in ids:
                reply = str(y[i]) if i not in miss else str((y[i] + 1) % 10) if miss[i] is None else miss[i]
                f.write(json.dumps({"i": i, "reply": reply}) + "\n")
    lean(out, d, "train", "2026-12-23")


if __name__ == "__main__":
    cmd, args = (sys.argv[1] if len(sys.argv) > 1 else ""), sys.argv[2:]
    todo = {"smoke": smoke, "draw": draw, "read": read, "lean": lean, "check": check, "report": report, "rehearse": rehearse}
    if cmd not in todo:
        sys.exit(__doc__)
    todo[cmd](*args)
