"""Starts the last training on Modal, and brings the result back.

    modal deploy modal_run.py                           puts the program on Modal (once, and again after any change). Costs nothing to speak of
    modal run modal_run.py::start --dollars 30          starts it, or goes on after a pause. A second start waits until the first one has ended or paused
    modal run modal_run.py::state                       how far it is and what it cost, without any score
    modal run modal_run.py::fetch                       saves the result as results.zip, once it has ended

`dollars` is what the run may have used in all, counted at the prices of modal.com/pricing before any credit. It can't go above 80.
"""
import json, os, subprocess, sys
from pathlib import Path

import modal

HERE = Path(__file__).resolve().parent
LEAN = "lean-4.37.0-rc2-linux"
CODE = ["fifth.py", "fourth.py", "first.py", "check.py", "score.py", "fixed.py", "solve.py", "train.py", "levels.py", "lean_check.py", "challenges.py", "questions.py", "kinds.py",
        "sources.py", "answers.py", "asking.py", "settings.json", "prompt-question.md"]
app, volume = modal.App("organum-last-training"), modal.Volume.from_name("organum-last-training", create_if_missing=True)
image = (modal.Image.debian_slim(python_version="3.12").apt_install("curl", "zstd")
         .pip_install("vllm==0.30.0", "trl==1.20.0", "transformers==5.27.1", "peft==0.22.0", "accelerate==1.16.0", "datasets==5.2.0")
         .run_commands(f"curl -sSL https://github.com/leanprover/lean4/releases/download/v4.37.0-rc2/{LEAN}.tar.zst | tar --zstd -x -C /opt", f"/opt/{LEAN}/bin/lean --version")
         .env({"LEAN": f"/opt/{LEAN}/bin/lean", "HF_HOME": "/data/models", "PYTHONUNBUFFERED": "1"}))
if modal.is_local():
    for n in CODE:
        image = image.add_local_file(HERE / n, f"/root/reward/{n}")
    image = image.add_local_dir(HERE / "fifth-questions", "/root/reward/fifth-questions")


@app.function(image=image, gpu="A100-80GB", cpu=4, memory=32768, timeout=24 * 3600, volumes={"/data": volume}, max_containers=1)
def train(dollars: float):
    done = subprocess.Popen([sys.executable, "/root/reward/fifth.py", "/root/reward/fifth-questions", "/data/out", str(dollars)], cwd="/root/reward")
    while True:
        try:
            code = done.wait(60)
            break
        except subprocess.TimeoutExpired:
            volume.commit()                          # so that an interruption loses little
    volume.commit()
    if code not in (0, 75, 76):                      # 75 and 76: paused, for the money or because Modal ends a run after 24 hours
        raise RuntimeError("the run stopped with an error; the message is above. Starting it again continues from the last saved point")


@app.function(image=modal.Image.debian_slim(), volumes={"/data": volume})
def look() -> dict:
    out = Path("/data/out")
    lines = lambda p: sum(1 for _ in open(p)) if p.exists() else 0
    rate = 0.00087
    return {"used, dollars": round(sum(float(p.read_text()) for p in out.glob("meter/*.txt")) * rate, 2), "paused": (out / "pause").exists(), "finished": (out / "summary.json").exists(),
            "plan": json.loads((out / "plan.json").read_text()) if (out / "plan.json").exists() else None,
            "training steps done": {s: lines(out / f"training-{s}/tries.jsonl") // 64 for s in (1, 2)}}


@app.function(image=modal.Image.debian_slim(), volumes={"/data": volume}, timeout=1800)
def pack() -> bytes:
    import io, zipfile
    out, buf = Path("/data/out"), io.BytesIO()
    if not (out / "summary.json").exists():
        return b""
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
        for p in sorted(out.rglob("*")):
            if p.is_file() and "trainer" not in p.parts and not any(x.endswith(".parts") for x in p.parts):
                z.write(p, p.relative_to(out))
    return buf.getvalue()


@app.local_entrypoint()
def start(dollars: float = 30):
    if not 0 < dollars <= 80:
        sys.exit("dollars must be above 0 and at most 80")
    if look.remote()["finished"]:
        sys.exit("The run has ended. Get the result with: modal run modal_run.py::fetch")
    call = modal.Function.from_name(app.name, "train").spawn(dollars)        # the one that was deployed, which doesn't need this laptop
    print(f"Started. It pauses by itself at ${dollars:g}. You can close this window and the laptop.\nCheck on it with: modal run modal_run.py::state\n({call.object_id})")


@app.local_entrypoint()
def state():
    print(json.dumps(look.remote(), indent=1))


@app.local_entrypoint()
def fetch():
    data = pack.remote()
    if not data:
        sys.exit("The run hasn't ended yet, so there is no result.")
    Path("results.zip").write_bytes(data)
    print("Saved results.zip")
