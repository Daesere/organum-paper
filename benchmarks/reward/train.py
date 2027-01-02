"""Training on open challenges: the model writes a claim and its proof, Lean checks it, and the proved claim is the reward.

    python train.py try    CHALLENGES.json OUT.jsonl plain|examples [ADAPTER]            8 tries per challenge, no training
    python train.py train  CHALLENGES.json OUT_DIR plain|examples SEED STEPS [HOURS STOP_AT]    one training

Lean sees a submission only after the model has written it. Nothing here knows which claims are true. Settings come from
settings.json; the environment variable MODEL replaces the model's name (used by the tests).
"""
import json, os, sys, time
from pathlib import Path

import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

from challenges import WORDS
from lean_check import check_all, parse, reward

HERE = Path(__file__).resolve().parent
S = {**json.loads((HERE / "settings.json").read_text()), **json.loads(os.environ.get("SETTINGS", "{}"))}     # a run may replace some
MODEL, GPU = os.environ.get("MODEL", S["model"]), torch.cuda.is_available()
HALF = torch.bfloat16 if S.get("bf16") else torch.float16                       # bf16 for cards that have it (the fifth run)
PAUSED = 75                                                                     # the exit code after a pause
SYSTEM = "You are an expert in mathematics and proving theorems in Lean 4."     # from the model's card
START = "```lean4\ntheorem claim :"                                             # the reply starts here, so no long thinking first


# Styles that let the model work out its numbers before it names them. "worked" also shows how, in the example.
WORK_START = "Working:"
WORKING = """Working: at weight 0, R01 is worse by 10 * (50 - 20) = 300. Each step of the weight makes up 9 - 4 = 5. 300 / 5 = 60. So R01 is still worse at 59, and no worse from 60 up.
"""


# "started" also begins the reply with the first words of that arithmetic, which keeps it short.
WORK_STYLES = {"work": WORK_START, "worked": WORK_START, "started": WORK_START + " at weight 0, R01 is worse by 10 * ("}


def load():
    kw = {"dtype": HALF, "device_map": {"": 0}} if GPU else {"dtype": torch.float32}
    return AutoTokenizer.from_pretrained(MODEL), AutoModelForCausalLM.from_pretrained(MODEL, **kw).eval()


def prompt(tok, c, style):
    if "claims" in c:                                # a question of the fourth run
        from asking import text
        chat = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": text(c, style)}]
        return tok.apply_chat_template(chat, tokenize=False, add_generation_prompt=True, enable_thinking=False) + WORK_STYLES[style]
    if style in WORK_STYLES:
        text = (HERE / "prompt-work.md").read_text().replace("{ENGLISH}", c["english"]).replace("{WORDS}", c["words"]).replace("{LEAN}", c["lean"])
        chat = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": text.replace("{WORKING}", "" if style == "work" else WORKING).strip()}]
        # Qwen3 would otherwise think at length first; Kimina's template doesn't know the switch, and ignores it.
        return tok.apply_chat_template(chat, tokenize=False, add_generation_prompt=True, enable_thinking=False) + WORK_STYLES[style]
    text = (HERE / ("prompt-change.md" if c["kind"] == "change" else "prompt.md")).read_text().replace("{ENGLISH}", c["english"]).replace("{WORDS}", c.get("words", WORDS)).replace("{LEAN}", c["lean"])
    if style == "examples":
        text += (HERE / "examples.md").read_text()
    chat = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": text.strip()}]
    return tok.apply_chat_template(chat, tokenize=False, add_generation_prompt=True) + START


def submitted(reply, style, claims=None):
    """What Lean gets: all of it, or in the styles with working, the last complete code block with a readable `theorem claim :`."""
    if style not in WORK_STYLES:
        return reply
    texts = reply.split("theorem claim :")[1:]
    whole = [t for t in texts if "```" in t and parse(t, claims)]
    return (whole or [""])[-1]


def settle(C, replies):
    """(proved claim or None, reward) per reply. Two Lean processes, since two trainings share Kaggle's four cores."""
    got = check_all(list(zip(C, replies)), S.get("lean_jobs", 2))
    if C and "claims" in C[0]:
        from answers import pay
        return [(g, pay(c["pay"], g)) for c, g in zip(C, got)]
    return [(g, reward(g) ** S.get("power", 1)) for g in got]


def jsonl(path):
    return [json.loads(x) for x in Path(path).read_text().splitlines()]


def save(rows, path):
    tmp = Path(str(path) + ".part")
    tmp.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows))
    tmp.rename(path)


@torch.no_grad()
def tries(model, tok, C, out, style):
    """The same number of tries, drawn in the same way, before and after training."""
    tok.padding_side = "left"
    torch.manual_seed(0)
    rows, batch, parts = [], S.get("challenges_at_once", 4), Path(str(out) + ".parts") if S.get("pause") else None
    for i in range(0, len(C), batch):
        if parts:                                    # a run that can be paused: each part has its own seed and is saved, so a pause changes nothing
            part_file = parts / f"{i:05d}.jsonl"
            if part_file.exists():
                rows += jsonl(part_file)
                continue
            if Path(S["pause"]).exists():
                sys.exit(PAUSED)
            parts.mkdir(exist_ok=True)
            torch.manual_seed(i)
            done = len(rows)
        part = C[i:i + batch]
        x = tok([prompt(tok, c, style) for c in part], return_tensors="pt", padding=True, add_special_tokens=False).to(model.device)
        with torch.autocast("cuda", HALF, enabled=GPU):
            y = model.generate(**x, max_new_tokens=S["max_proof_tokens"], do_sample=True, temperature=1.0, top_p=1.0, top_k=0,
                               num_return_sequences=S["tries"])
        replies = tok.batch_decode(y[:, x["input_ids"].shape[1]:], skip_special_tokens=True)
        owner = [c for c in part for _ in range(S["tries"])]
        rows += [{"id": c["id"], "kind": c["kind"], "proved": g, "reward": p, "reply": r}
                 for c, r, (g, p) in zip(owner, replies, settle(owner, [submitted(r, style, c.get("claims")) for c, r in zip(owner, replies)]))]
        if parts:
            save(rows[done:], part_file)
        print(f"{Path(out).stem}: {i + len(part)}/{len(C)} challenges tried", flush=True)
    save(rows, out)


def share(rows, first, last):
    """The share of accepted tries in the steps from first up to, not including, last."""
    return average(rows, first, last, lambda r: r["proved"] is not None)


def average(rows, first, last, what=lambda r: r["reward"]):
    v = [what(r) for r in rows if first <= r["step"] < last]
    return sum(v) / max(1, len(v))


def train(C, out, style, seed, steps, hours=None, stop_at=None):
    """C is a list of challenges, or levels for the matchmaker."""
    levels = C if isinstance(C, dict) else None
    if levels:
        C = [c for v in levels.values() for w in (v.values() if isinstance(v, dict) else [v]) for c in w]
    return _train(C, levels, out, style, seed, steps, hours, stop_at)


def _train(C, levels, out, style, seed, steps, hours, stop_at):
    """Continues from its last checkpoint, if there is one. Ends early after `hours`, or at step `stop_at` if the average
    reward was no higher in the second half up to there than in the first."""
    from datasets import Dataset
    from peft import LoraConfig
    from transformers import PrinterCallback, TrainerCallback
    from trl import GRPOConfig, GRPOTrainer
    out.mkdir(parents=True, exist_ok=True)
    tok, model = load()
    by_id, path, start = {c["id"]: c for c in C}, out / "tries.jsonl", time.time()
    points = sorted((p.parent for p in (out / "trainer").glob("checkpoint-*/trainer_state.json")), key=lambda p: int(p.name.split("-")[1]))
    past = int(points[-1].name.split("-")[1]) if points else 0
    save([r for r in map(json.loads, path.read_text().splitlines()) if r["step"] < past] if past else [], path)
    log, ended = open(path, "a"), {"why": "all steps done"}
    if levels:
        from levels import ByKind, Matchmaker
        match, given = (ByKind if isinstance(next(iter(levels.values())), dict) else Matchmaker)(levels, seed), {}
        done = {}
        for r in jsonl(path):
            done.setdefault((r["step"], r["id"]), []).append(r["reward"])
        for (_, i), v in done.items():
            match.result(i, v)

        def pick(batch):
            """Called when a place in the training is filled, so the choice can depend on the results so far."""
            for n in batch["place"]:
                if n not in given:
                    given[n] = by_id[match.next()] if n >= past * S["challenges_per_step"] else C[0]
            return {"prompt": [prompt(tok, given[n], style) for n in batch["place"]], "id": [given[n]["id"] for n in batch["place"]]}
    clock, worked = {"lean": 0.0, "paused": False, "steps": []}, out / "seconds.json"
    before = json.loads(worked.read_text()) if S.get("pause") and worked.exists() else 0.0

    def pay(completions, id, trainer_state, **_):
        t, owner = time.time(), [by_id[i] for i in id]
        got = settle(owner, [submitted(r, style, c.get("claims")) for c, r in zip(owner, completions)])
        for c, r, (g, p) in zip(owner, completions, got):
            log.write(json.dumps({"step": trainer_state.global_step, "id": c["id"], "kind": c["kind"], "proved": g, "reward": p,
                                  "reply": r}, ensure_ascii=False) + "\n")
        log.flush()
        if levels:
            for i in range(0, len(id), S["tries"]):
                assert len(set(id[i:i + S["tries"]])) == 1
                match.result(id[i], [p for _, p in got[i:i + S["tries"]]])
        clock["lean"] += time.time() - t
        print(f"{out.name}: step {trainer_state.global_step + 1}/{steps}", flush=True)
        return [p for _, p in got]

    parts = S["challenges_per_step"] * S["tries"] // S["micro_batch"]
    cfg = GRPOConfig(
        output_dir=str(out / "trainer"), seed=seed, data_seed=seed, max_steps=steps, num_generations=S["tries"],
        per_device_train_batch_size=S["micro_batch"], gradient_accumulation_steps=parts, steps_per_generation=min(parts, S.get("at_once", 32) // S["micro_batch"]),     # at most 32 replies are written at once, to fit the card
        max_completion_length=S["max_proof_tokens"], loss_type="grpo", beta=0.0, temperature=1.0, learning_rate=S["learning_rate"],
        lr_scheduler_type="constant", max_grad_norm=S["max_grad_norm"], fp16=GPU and not S.get("bf16"), bf16=GPU and bool(S.get("bf16")), use_cpu=not GPU,
        gradient_checkpointing=True, logging_steps=1, save_strategy="steps", save_steps=10,
        save_total_limit=2 if S.get("pause") else 1, **S.get("vllm", {}), shuffle_dataset=not levels, report_to="none", disable_tqdm=True)

    class Trainer(GRPOTrainer):
        """If all tries at a challenge earned the same, they teach nothing: their part of the loss has no gradient. Leaving out
        the computation changes no result, and saves most of the time while few tries are accepted."""
        def compute_loss(self, model, inputs, **kw):
            if steps == 1 or S.get("always") or inputs["advantages"].any():          # a single step is the test of the memory
                return super().compute_loss(model, inputs, **kw)
            return sum(p.sum() for p in model.parameters() if p.requires_grad) * 0.0

    class Stop(TrainerCallback):
        def on_step_end(self, args, state, control, **_):
            n = state.global_step
            clock["steps"].append(time.time())
            if S.get("pause"):                       # the hours count over all sessions
                worked.write_text(json.dumps(before + time.time() - start))
            if n == stop_at and n < steps:
                rows = [json.loads(x) for x in path.read_text().splitlines()]
                if average(rows, n // 2, n) <= average(rows, 0, n // 2):
                    ended["why"], control.should_training_stop = f"the average reward didn't rise by step {n}", True
            if hours and (before + time.time() - start) / 3600 > hours:
                ended["why"], control.should_training_stop = "the time limit", True
            if S.get("pause") and Path(S["pause"]).exists() and n < steps:
                clock["paused"] = control.should_save = control.should_training_stop = True

    tr = Trainer(model=model, reward_funcs=pay, args=cfg, processing_class=tok,
                     train_dataset=Dataset.from_dict({"place": list(range(steps * S["challenges_per_step"]))}).with_transform(pick) if levels else
                     Dataset.from_list([{"prompt": prompt(tok, c, style), "id": c["id"]} for c in C]),
                     peft_config=LoraConfig(r=S["lora_rank"], lora_alpha=S["lora_rank"], target_modules="all-linear", task_type="CAUSAL_LM"))
    tr.remove_callback(PrinterCallback)          # its lines would show the rewards during the run
    tr.add_callback(Stop())
    tr.train(resume_from_checkpoint=str(points[-1]) if points else None)
    log.close()
    if clock["paused"]:
        sys.exit(PAUSED)
    tr.model.save_pretrained(out / "adapter")
    try:
        from huggingface_hub import model_info
        version = model_info(MODEL).sha
    except Exception as e:                       # only for the log
        version = f"unknown ({type(e).__name__})"
    return {"seed": seed, "steps": tr.state.global_step, "ended": ended["why"], "prompt": style, "model": MODEL, "model_version": version, "seconds": before + time.time() - start, "step_seconds": [b - a for a, b in zip(clock["steps"], clock["steps"][1:])],
            "lean_seconds": clock["lean"], "peak_gib": torch.cuda.max_memory_allocated() / 2**30 if GPU else None, "log": tr.state.log_history}


def main(a):
    C, out, style = json.loads(Path(a[1]).read_text()), Path(a[2]), a[3]
    if a[0] == "try":
        tok, model = load()
        if len(a) > 4:
            from peft import PeftModel
            model = PeftModel.from_pretrained(model, a[4])
        tries(model, tok, C, out, style)
    else:
        done = train(C, out, style, int(a[4]), int(a[5]), *([float(a[6]), int(a[7])] if len(a) > 6 else []))
        (out / "done.json").write_text(json.dumps(done, indent=1))      # last, so an interrupted training starts again


if __name__ == "__main__":
    main(sys.argv[1:])
