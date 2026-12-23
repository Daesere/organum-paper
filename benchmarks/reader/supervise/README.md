# Supervising the Fig. 1b read on Windows + WSL

WSL on the laptop has died under long runs (fatal machine checks, Dec 23). The read itself resumes safely after a
crash (`../resume_check/`), so the supervisor only has to start it again.

```
fig1b-run.sh           one launch, inside WSL: checks the key and that no other fig1b read runs, logs memory and disk
                       to mem.log every 5 minutes, runs read.py, and writes "<launch id> <exit code>" to fig1b.exit
fig1b-supervise.ps1    Windows PowerShell: runs fig1b-run.sh through wsl.exe; restarts it only when WSL died
                       (wsl.exe came back and no exit file carries this launch's id), at most -MaxRestarts times
test/                  a stand-in wsl.exe that kills the whole launch after a set time, and the cases below
```

Exit codes of the supervisor: those of read.py when it ended by itself (0 done, 1 error, 2 usage limit / credit / cap,
3 served by another model), 4 no OpenRouter key, 5 another fig1b read running, 10 WSL did not come back in 10 minutes,
11 restart limit reached. It never restarts after read.py ended by itself, whatever the code. Its log,
`fig1b-supervisor.log`, sits beside the .ps1 file: copy the .ps1 to a folder on C: (not `\\wsl$`), so the log survives a
WSL death. Neither script prints a verdict: read.py's output (progress lines, costs, errors) goes to fig1b.log.

The OpenRouter key: `fig1b-run.sh` takes it from `~/.organum-env` (one line `export OPENROUTER_API_KEY=...`, written
with an editor, `chmod 600`), since a command started by wsl.exe does not read `~/.bashrc`.

Tested on Linux with PowerShell 7.4 and the stand-in wsl.exe (Dec 23):
- two deaths, then read.py exits 0: 3 launches, supervisor exit 0;
- read.py exits 2, 1 or 3: 1 launch each, no restart, same exit code;
- more deaths than the limit (2): supervisor exit 11 after 3 launches;
- a death before the launch began, with an old exit file present: the old file is ignored and it relaunches;
- a real stand-in read (3 papers, real Lean, stand-in models) killed 3 times at 6 seconds: it finished on the 4th launch
  with every file equal to a run never killed.

Not tested: Windows PowerShell 5.1 itself, and a real WSL death.
