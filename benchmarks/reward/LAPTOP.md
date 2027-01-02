# Running the last training from the laptop

About 15 minutes of your time, then nothing until it pauses. It runs on Modal, so the laptop can be closed.

## 1. The account (in the browser)

1. Open an account at [modal.com](https://modal.com/signup). It asks for a payment card.
2. On the usage and billing page, check three things: the $30 of credit is there, the day it renews, and the highest budget you can set.
3. Set the limit for what you pay yourself (the "spend limit") to $0 for now, or to the lowest it takes. You can raise it later.

## 2. Start it (in Ubuntu on the laptop)

Save `last-training.zip` in Windows' Downloads folder. Then paste these into Ubuntu, one block at a time.

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
source ~/.local/bin/env
cd ~ && python3 -m zipfile -e /mnt/c/Users/*/Downloads/last-training.zip last-training && cd last-training
```

```bash
uvx modal@1.7.1 token new
```

This prints a link. Open it in the browser and approve.

```bash
uvx modal@1.7.1 deploy modal_run.py
```

This takes a few minutes the first time. Then the start:

```bash
uvx modal@1.7.1 run modal_run.py::start --dollars 28
```

## 3. Check on it

```bash
cd ~/last-training && uvx modal@1.7.1 run modal_run.py::state
```

It shows the dollars used, the plan, and the training steps done, but no score. After about 30 minutes "plan" should be filled in. If it isn't, or if Modal's page shows an
error, send me what it says. **A start that fails costs a dollar or two at most, and nothing is lost.**

## 4. After the pause

At about $28, after some 9 hours, it pauses and "paused" says true. Once the credit has renewed, or if you decide to pay, paste:

```bash
cd ~/last-training && uvx modal@1.7.1 run modal_run.py::start --dollars 58
```

The number is the total since the beginning, so this adds $30. The plan is made to end within $58. If it needs a little more, the same command with a higher number goes on; it never goes above 80.

## 5. The result

When "finished" says true:

```bash
cd ~/last-training && uvx modal@1.7.1 run modal_run.py::fetch && explorer.exe .
```

This opens the folder. Upload `results.zip` from there to the chat.
