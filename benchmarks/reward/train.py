"""Training-reward test: GRPO on a small open model, with Lean's verdicts or an AI judge as the reward.

    python train.py ask      QUESTIONS.json OUT.jsonl [ADAPTER]        greedy answers of the untrained or a trained model
    python train.py train    QUESTIONS.json OUT_DIR lean|judge SEED STEPS   one training; every answer is saved

Lean marked every possible answer of every question before this file sees them (questions.py), so the Lean reward is
a lookup and needs no Lean here. Settings come from settings.json; the environment variables MODEL and JUDGE replace
the two model names (used for the 3B fallback and by the tests).
"""
import json, os, re, sys, time
from pathlib import Path

import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

HERE = Path(__file__).resolve().parent
S = json.loads((HERE / "settings.json").read_text())
MODEL, JUDGE = os.environ.get("MODEL", S["model"]), os.environ.get("JUDGE", S["judge"])
GPU = torch.cuda.is_available()
DTYPE = torch.float16 if GPU else torch.float32
ANSWER = re.compile(r"ANSWER:[\s*]*(R\d\d|NONE)\b")


def answer(reply):
    """The last answer line's record code or NONE; None if there is none in that form."""
    found = ANSWER.findall(reply.upper())
    return found[-1] if found else None


def lean_accepts(q, reply):
    """Lean's verdict: `right` lists the answers its theorem marks true. No readable answer = not accepted."""
    return answer(reply) in q["right"]


def revision(name):
    """The exact version of a model that was downloaded, for the log."""
    try:
        from huggingface_hub import model_info
        return model_info(name).sha
    except Exception as e:                       # logging only: a local path or no network must not stop a run
        return f"unknown ({type(e).__name__})"


def load(name, four_bit=False):
    kw = {"dtype": DTYPE}
    if GPU:
        kw["device_map"] = {"": 0}
        if four_bit:
            from transformers import BitsAndBytesConfig
            kw["quantization_config"] = BitsAndBytesConfig(load_in_4bit=True, bnb_4bit_compute_dtype=torch.float16,
                                                           bnb_4bit_quant_type="nf4")
    return AutoModelForCausalLM.from_pretrained(name, **kw).eval()


class Judge:
    """One word, Yes or No, on the whole reply: Yes counts if the model finds it likelier than No."""

    def __init__(self):
        self.tok, self.model = AutoTokenizer.from_pretrained(JUDGE), load(JUDGE, four_bit=True)
        self.yes, self.no = (self.tok.encode(w, add_special_tokens=False)[0] for w in ("Yes", "No"))
        self.prompt = (HERE / "judge-prompt.md").read_text().strip()

    @torch.no_grad()
    def __call__(self, question, replies):
        """Verdicts on several replies to one question. The question is read once and shared between them."""
        text = self.tok.apply_chat_template([{"role": "user", "content": self.prompt}], tokenize=False,
                                            add_generation_prompt=True, enable_thinking=False)
        head, tail = text.split("{REPLY}")
        dev = self.model.device
        ids = lambda t: self.tok.encode(t, add_special_tokens=False)
        head = torch.tensor([ids(head.replace("{QUESTION}", question))], device=dev)
        cache = self.model(head, use_cache=True, logits_to_keep=1).past_key_values
        cache.batch_repeat_interleave(len(replies))
        ends = [ids(r + tail) for r in replies]
        n, m = head.shape[1], max(map(len, ends))
        x = torch.tensor([e + [0] * (m - len(e)) for e in ends], device=dev)
        mask = torch.tensor([[1] * (n + len(e)) + [0] * (m - len(e)) for e in ends], device=dev)
        pos = torch.arange(n, n + m, device=dev).expand(len(ends), -1)
        hidden = self.model.model(input_ids=x, attention_mask=mask, position_ids=pos, past_key_values=cache).last_hidden_state
        last = hidden[torch.arange(len(ends)), torch.tensor([len(e) - 1 for e in ends])]
        logits = self.model.lm_head(last)
        return (logits[:, self.yes] > logits[:, self.no]).tolist()


def chat(q):
    return [{"role": "user", "content": q["prompt"]}]


@torch.no_grad()
def ask(model, tok, Q, out, batch=16):
    """One greedy answer per question, saved with Lean's verdict."""
    tok.padding_side = "left"
    rows = []
    for i in range(0, len(Q), batch):
        part = Q[i:i + batch]
        x = tok([tok.apply_chat_template(chat(q), tokenize=False, add_generation_prompt=True) for q in part],
                return_tensors="pt", padding=True, add_special_tokens=False).to(model.device)
        with torch.autocast("cuda", torch.float16, enabled=GPU):
            y = model.generate(**x, max_new_tokens=S["max_reply_tokens"], do_sample=False, temperature=None, top_p=None, top_k=None)
        for q, r in zip(part, tok.batch_decode(y[:, x["input_ids"].shape[1]:], skip_special_tokens=True)):
            rows.append({"id": q["id"], "right": lean_accepts(q, r), "answer": answer(r), "reply": r})
        print(f"asked {len(rows)}/{len(Q)}", flush=True)
    tmp = Path(str(out) + ".part")
    tmp.write_text("".join(json.dumps(r) + "\n" for r in rows))
    tmp.rename(out)


def train(Q, out, arm, seed, steps):
    from datasets import Dataset
    from peft import LoraConfig
    from trl import GRPOConfig, GRPOTrainer
    out.mkdir(parents=True, exist_ok=True)
    tok, model = AutoTokenizer.from_pretrained(MODEL), load(MODEL)
    judge = Judge() if arm == "judge" else None
    by_id, k = {q["id"]: q for q in Q}, S["answers_per_question"]
    log, clock = open(out / "answers.jsonl", "w"), {"judge": 0.0, "steps": []}

    def reward(prompts, completions, id, trainer_state, **_):
        t, replies, got = time.time(), [c[0]["content"] for c in completions], []
        for i in range(0, len(replies), k):      # the k answers to one question arrive together
            q, part = by_id[id[i]], replies[i:i + k]
            assert set(id[i:i + k]) == {q["id"]}
            lean = [lean_accepts(q, r) for r in part]
            said = judge(q["prompt"], part) if judge else [None] * len(part)
            for r, l, j in zip(part, lean, said):
                pay = j if judge else l
                got.append(float(pay))
                log.write(json.dumps({"step": trainer_state.global_step, "id": q["id"], "answer": answer(r), "lean": l,
                                      "judge": j, "reward": pay, "reply": r}) + "\n")
        log.flush()
        clock["judge"] += time.time() - t
        clock["steps"].append(time.time())
        print(f"{out.name}: step {len(clock['steps'])}/{steps}", flush=True)
        return got

    size = S["questions_per_step"] * k
    cfg = GRPOConfig(
        output_dir=str(out / "trainer"), seed=seed, data_seed=seed, max_steps=steps, num_generations=k,
        per_device_train_batch_size=S["micro_batch"], gradient_accumulation_steps=size // S["micro_batch"],
        steps_per_generation=size // S["micro_batch"], max_completion_length=S["max_reply_tokens"], loss_type="grpo", beta=0.0,
        temperature=1.0, learning_rate=S["learning_rate"], lr_scheduler_type="constant", max_grad_norm=S["max_grad_norm"],
        fp16=GPU, bf16=False, use_cpu=not GPU, gradient_checkpointing=True, logging_steps=1, save_strategy="no", report_to="none", disable_tqdm=True)
    data = Dataset.from_list([{"prompt": chat(q), "id": q["id"]} for q in Q])
    tr = GRPOTrainer(model=model, reward_funcs=reward, args=cfg, train_dataset=data, processing_class=tok,
                     peft_config=LoraConfig(r=S["lora_rank"], lora_alpha=S["lora_rank"], target_modules="all-linear", task_type="CAUSAL_LM"))
    from transformers import PrinterCallback
    tr.remove_callback(PrinterCallback)          # its lines would show the share of right answers during the run
    start = time.time()
    tr.train()
    log.close()
    tr.model.save_pretrained(out / "adapter")
    done = {"arm": arm, "seed": seed, "steps": steps, "model": MODEL, "model_revision": revision(MODEL),
            "judge": JUDGE if judge else None, "judge_revision": revision(JUDGE) if judge else None,
            "seconds": time.time() - start, "reward_seconds": clock["judge"],
            "first_step_seconds": clock["steps"][1] - clock["steps"][0] if len(clock["steps"]) > 1 else None,
            "peak_gib": torch.cuda.max_memory_allocated() / 2**30 if GPU else None, "log": tr.state.log_history}
    return tr.model, tok, done


def main(a):
    Q = json.loads(Path(a[1]).read_text())
    if a[0] == "ask":
        tok, model = AutoTokenizer.from_pretrained(MODEL), load(MODEL)
        if len(a) > 3:
            from peft import PeftModel
            model = PeftModel.from_pretrained(model, a[3])
        ask(model, tok, Q, Path(a[2]))
    elif a[0] == "train":
        out = Path(a[2])
        if (out / "done.json").exists():
            return print(out, "is already finished")
        _, _, done = train(Q, out, a[3], int(a[4]), int(a[5]))
        (out / "done.json").write_text(json.dumps(done, indent=1))      # last, so an interrupted training starts again
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
