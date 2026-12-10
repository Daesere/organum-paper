"""The model caller for reading papers: one call to a model with the paper text and the public library.

The call sees only these two things plus the instruction the caller passes in. It never reads
`challenges/` or `private/` (hidden cases and answers live there); `public_library` refuses such
paths. The instruction (the formalisation prompt) and the output format are not chosen here: they
are parameters. Needs the `anthropic` package and `ANTHROPIC_API_KEY` in the environment.
"""
from __future__ import annotations

from pathlib import Path

HAIKU = "claude-haiku-5-5"
FORBIDDEN_PARTS = ("private", "challenges")


def public_library(root: Path) -> str:
    """The text of every `.lean` file of the library (`Organum.lean` and `Organum/`), with file names.
    Refuses a root whose path holds `private` or `challenges`; skips any file that does."""
    root = Path(root).resolve()
    if any(p in FORBIDDEN_PARTS for p in root.parts):
        raise ValueError(f"{root} is not public")
    files = [root / "Organum.lean"] + sorted((root / "Organum").rglob("*.lean"))
    out = []
    for f in files:
        rel = f.relative_to(root)
        if any(p in FORBIDDEN_PARTS for p in rel.parts):
            continue
        out.append(f"-- FILE: {rel}\n{f.read_text()}")
    return "\n\n".join(out)


def build_messages(instruction: str, paper_text: str, library_text: str) -> list[dict]:
    """The whole input of a call: instruction, library, paper. Nothing else."""
    body = (f"{instruction}\n\n<library>\n{library_text}\n</library>\n\n<paper>\n{paper_text}\n</paper>")
    return [{"role": "user", "content": body}]


def read_paper(instruction: str, paper_text: str, library_text: str, *, model: str = HAIKU,
               max_tokens: int = 1024, client=None) -> dict:
    """One call. Returns `{"text", "input_tokens", "output_tokens", "model"}`."""
    if client is None:
        import anthropic
        client = anthropic.Anthropic()
    r = client.messages.create(model=model, max_tokens=max_tokens,
                               messages=build_messages(instruction, paper_text, library_text))
    return {"text": "".join(b.text for b in r.content if b.type == "text"),
            "input_tokens": r.usage.input_tokens, "output_tokens": r.usage.output_tokens, "model": model}
