# Fig. 1b on another machine

Why: the laptop's WSL died twice with a fatal CPU machine check (Dec 23), so the 18 to 24 hour run moves to a machine
that has not shown one. Nothing below is set up yet. Latest lock: Dec 25, 12 PM Toronto.

## What the machine needs

| | Needed | Why |
|---|---|---|
| CPU | x86-64, 2 cores (4 is comfortable) | the reader runs one step at a time; the pinned CLI binary is x86-64 Linux |
| Memory | 4 GB, 8 GB to be safe | peak about 2 GB: the Lean step that lists declarations (1.8 GB resident, 0.5 GB its own), or one CLI call |
| Disk | 20 GB free | Lean toolchain about 1.5 GB; the run about 1 to 3 GB (each drawn e-print kept twice, by the draw and the read); the dev check about 0.3 GB |
| Network | HTTPS to github.com, arxiv.org, export.arxiv.org, openrouter.ai, claude.ai and api.anthropic.com | |
| Uptime | about 26 hours unattended | run inside `tmux`, so a dropped SSH session doesn't stop it |

Any of these works: a spare Linux computer, a rented Ubuntu 24.04 server (4 vCPU, 8 GB, 40 GB disk is plenty), or a
spare Windows computer with WSL (see the end). Use the user name `thoma`, so every path below holds as written.

## Setup (Thomas, once)

Each line is one command. Nothing here prints the OpenRouter key or the sign-in.

```
sudo apt update && sudo apt install -y git python3 python3-pip curl tmux unzip
sudo adduser thoma            # only if the machine has no user thoma; then log in as thoma
curl -sSfL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none
echo 'export PATH="$HOME/.elan/bin:$PATH"' >> ~/.bashrc
python3 -m pip install --user pypdf==6.17.0 || python3 -m pip install --user --break-system-packages pypdf==6.17.0   # the pin in requirements.txt; lock.py refuses without it
mkdir -p /home/thoma/organum-data/claude-2.1.353 /home/thoma/organum-data/reader /home/thoma/projects
```

From the laptop, copy the pinned CLI and the dev check's two drawn-paper files (small; they fix the same 10 dev papers):

```
scp /home/thoma/organum-data/claude-2.1.353/claude thoma@MACHINE:/home/thoma/organum-data/claude-2.1.353/claude
scp /home/thoma/projects/organum-paper-fig1b/benchmarks/dev1b.json /home/thoma/projects/organum-paper-fig1b/benchmarks/dev1b-claims.json thoma@MACHINE:/home/thoma/
```

On the new machine:

```
chmod +x /home/thoma/organum-data/claude-2.1.353/claude && sha256sum /home/thoma/organum-data/claude-2.1.353/claude   # must equal the laptop's
DISABLE_AUTOUPDATER=1 /home/thoma/organum-data/claude-2.1.353/claude     # once: /login with the subscription account, then /exit
```

The OpenRouter key: add one line `export OPENROUTER_API_KEY=...` to `~/.bashrc` with an editor (not `echo`, which
leaves it in the shell history), then `chmod 600 ~/.bashrc` and open a new shell. If Claude Code drives the steps, install
it as usual and start it from that shell, so its commands inherit the key.

The repository (private: sign in to GitHub with `gh auth login` or a token first), and the Fig. 1b code:

```
git clone https://github.com/Daesere/organum-paper /home/thoma/projects/organum-paper
cd /home/thoma/projects/organum-paper && git fetch origin pull/23/head && git worktree add --detach ../organum-paper-fig1b FETCH_HEAD
mv /home/thoma/dev1b.json /home/thoma/dev1b-claims.json /home/thoma/projects/organum-paper-fig1b/benchmarks/
```

Organum itself is cloned by `read.py` at tag v0.2.0, and elan fetches its Lean toolchain (v4.37.0-rc2) on the first build.

## What to copy, what to redo

Copy only the two drawn-paper files. Redo the dev check's Fig. 1b steps on the new machine: the lock records that
machine's CLI path, Python and Lean, and `lock.py` reads the `dev1b-join` run made there. The laptop's 9 dev papers stay
on the laptop; they already exercised the gate-only read, so commands 2 to 6 are not repeated. The short dev check below
takes about 1 hour and about $3 of OpenRouter.

## Step 0, before every prompt

```
pgrep -af '[p]ython3 .*(read|judge|freeze|plant|draw_arxiv|lock)\.py|[r]un_haiku|[l]ake (build|env)|[l]ean --run|[c]laude-2\.1\.353/claude -p'
```
Must print nothing (exit 1 with no output is the pass). The brackets keep it from matching itself, and an editor's
`lean --server` is not matched.

```
grep MemAvailable /proc/meminfo          # at least 3000000 kB
df -BG --output=avail /home/thoma        # at least 20G
nohup setsid sh -c 'while sleep 300; do date -Is; grep MemAvailable /proc/meminfo; df -BG --output=avail /home/thoma | tail -1; done' >> /home/thoma/organum-data/reader/mem.log 2>&1 &
```

## Short dev check (on the new machine)

```
FIG1B-DEV-NEWMACHINE. The usual preflight, then step 0 of benchmarks/reader/OTHER-MACHINE.md. Run each command as written; each sets its own folder and environment. Stop if one fails and don't work around it. OPENROUTER_API_KEY must be set (check without printing it).

1. env -i HOME=/home/thoma USER=thoma PATH=/usr/local/bin:/usr/bin:/bin DISABLE_AUTOUPDATER=1 /home/thoma/organum-data/claude-2.1.353/claude -p --model claude-opus-5-5 --tools "" --setting-sources "" --strict-mcp-config --settings '{"switchModelsOnFlag": false}' --output-format json --no-session-persistence "Reply OK" > /tmp/probe.json && python3 -c 'import json; j=json.load(open("/tmp/probe.json")); print(j.get("result"), sorted(j.get("modelUsage") or {}))'
   Must print OK and ['claude-opus-5-5'].
2. cd /home/thoma/projects/organum-paper-fig1b/benchmarks/reader && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH=/home/thoma/.elan/bin:/usr/local/bin:/usr/bin:/bin READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude python3 read.py --run dev1b-join --papers /home/thoma/projects/organum-paper-fig1b/benchmarks/dev1b-claims.json --route sub --grow --full --join both --headline-max-usd 5 --only $(python3 -c 'import json; print(*[p["id"] for p in json.load(open("/home/thoma/projects/organum-paper-fig1b/benchmarks/dev1b-claims.json"))["papers"][:3]])')
   Exit 1: stop and report the traceback in full. Exit 2: report the reason. Exit 3: report only the "asked" and "served" fields of served-mismatch.jsonl.
3. cd /home/thoma/projects/organum-paper-fig1b/benchmarks/reader && python3 report.py --run dev1b-join
4. cd /home/thoma/projects/organum-paper-fig1b/benchmarks/reader && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH=/home/thoma/.elan/bin:/usr/local/bin:/usr/bin:/bin READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude python3 lock.py --figure 1b --draw-seed 7714093 --library-dir /home/thoma/organum-data/reader/dev1b-join/library --headline-run dev1b-join --n 100 --drawn 180 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex --window 2026-11-01 2026-12-18 --claim-rule numbers-or-comparisons --out /tmp/frozen-1b-dry.json
   A dry run: it writes only /tmp/frozen-1b-dry.json and makes no model call.

Report: the exit code of each step, step 1's line, refusals, any stop, the report's "served by any other model" line, imputed and OpenRouter cost, and the last lines of mem.log.
```

The dev check passes if step 1 prints OK and ['claude-opus-5-5'], steps 2 to 4 exit 0, and the report's served line reads 0.

## Lock and run (on the new machine, only after the dev check passes)

Start `tmux new -s fig1b` first, and run this inside it.

```
FIG1B-LOCK-AND-RUN. The usual preflight, then step 0 of benchmarks/reader/OTHER-MACHINE.md. Run each command as written; each sets its own folder and environment. Stop if one fails and don't work around it. Never print, summarise or describe any judge verdict, pass count, accepted count or which papers joined the library: report only progress, costs, times and errors. OPENROUTER_API_KEY must be set (check without printing it).

1. cd /home/thoma/projects/organum-paper && git fetch origin pull/23/head && git worktree add -b fig1b-real ../organum-paper-fig1b-real FETCH_HEAD
2. cd /home/thoma/projects/organum-paper-fig1b-real/benchmarks/reader && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH=/home/thoma/.elan/bin:/usr/local/bin:/usr/bin:/bin READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude python3 lock.py --figure 1b --draw-seed 7714093 --library-dir /home/thoma/organum-data/reader/dev1b-join/library --headline-run dev1b-join --n 100 --drawn 180 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex --window 2026-11-01 2026-12-18 --claim-rule numbers-or-comparisons
3. cd /home/thoma/projects/organum-paper-fig1b-real && git add benchmarks/frozen-1b.json && git commit -m "FIG1B-REAL: lock" && git push -u origin fig1b-real
4. cd /home/thoma/projects/organum-paper-fig1b-real/benchmarks/reader && python3 draw_arxiv.py --seed 7714093 --n 180 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex --window 2026-11-01 2026-12-18 --out /home/thoma/projects/organum-paper-fig1b-real/benchmarks/test-1b-drawn.json
5. cd /home/thoma/projects/organum-paper-fig1b-real/benchmarks/reader && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH=/home/thoma/.elan/bin:/usr/local/bin:/usr/bin:/bin READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude python3 freeze.py --papers /home/thoma/projects/organum-paper-fig1b-real/benchmarks/test-1b-drawn.json --out /home/thoma/projects/organum-paper-fig1b-real/benchmarks/test-1b.json --route sub --n-claims 2 --n-papers 100 --claim-rule numbers-or-comparisons
6. cd /home/thoma/projects/organum-paper-fig1b-real && git add benchmarks/test-1b-drawn.json benchmarks/test-1b.json && git commit -m "FIG1B-REAL: draw and frozen claims, before any reading" && git push
7. In the background: cd /home/thoma/projects/organum-paper-fig1b-real/benchmarks/reader && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH=/home/thoma/.elan/bin:/usr/local/bin:/usr/bin:/bin READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude python3 read.py --run fig1b --papers /home/thoma/projects/organum-paper-fig1b-real/benchmarks/test-1b.json --route sub --grow --full --join both --headline-max-usd 80 --real --frozen /home/thoma/projects/organum-paper-fig1b-real/benchmarks/frozen-1b.json > /home/thoma/organum-data/reader/fig1b.log 2>&1; echo $? > /home/thoma/organum-data/reader/fig1b.exit
   Exit 2: a usage limit, OpenRouter credit, or the $80 cap. For a usage limit, run the same command again after the reset. For the cap or credit, stop and report the spend. Exit 3 (a call served by another model): stop and report only the "asked" and "served" fields of served-mismatch.jsonl. Exit 1: stop and report the traceback in full. If the machine or the shell dies (no fig1b.exit written): do step 0 again and run the same command; the reader resumes without losing or changing a saved read.
8. When every paper is done, don't run report.py and don't open the run folder's judge files.

Report: the draw's funnel by category (printed by step 4), papers skipped at the freeze, papers done, refusals, any stop, imputed cost and OpenRouter spend, start and end times, the last lines of mem.log, and any error in full.
```

## Timeline

Setup about 1 hour; dev check about 1 hour; lock, draw and freeze about 1.5 hours; reading 18 to 24 hours with about
two usage-limit waits. Starting setup by Dec 24, 9 AM Toronto leaves the lock at about noon on Dec 24 and the run done
by about noon on Dec 25, a day before the Dec 26 cut-off. The latest lock stays Dec 25, 12 PM.

## A spare Windows computer with WSL

The same steps, inside Ubuntu on WSL, with these additions:
- `%UserProfile%\.wslconfig`: `[wsl2]` `memory=8GB` `swap=4GB` (leave Windows room), then `wsl --shutdown`.
- WSL's disk file lives on C:, so C: needs 30 GB free.
- Power settings: never sleep while plugged in; keep it plugged in.
- Check first that its WSL has no kernel-panic files: `ls /mnt/c/Users/<user>/AppData/Local/Temp/wsl-crashes` should list none.

## A Mac

Possible, but it changes more: the pinned binary is the Linux build, so the Mac needs the macOS build of CLI 2.1.353
(same version string, other file, other `client_path` in the lock); there is no `/proc/meminfo` or `free`, so step 0's
memory lines become `vm_stat` and `df -g /Users/thoma`; paths become `/Users/thoma/...`; install Python 3 and git with
Homebrew; run `caffeinate -i` beside the run so it does not sleep. The reader itself runs the same. A Linux machine or
WSL is simpler.
