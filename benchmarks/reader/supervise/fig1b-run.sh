#!/bin/bash
# One launch of the Fig. 1b read, run inside WSL by fig1b-supervise.ps1 (or by hand). When read.py ends by itself, its
# exit code goes to $D/fig1b.exit; if WSL dies first, that file is missing, which is how the supervisor tells the two
# apart. Prints only progress lines, costs and errors: read.py prints no verdict.
set -u
TOKEN=${1:-by-hand}        # the supervisor's launch id: an exit file from an earlier launch never counts
R=${FIG1B_REPO:-/home/thoma/projects/organum-paper-fig1b-real/benchmarks}
D=${FIG1B_DATA:-/home/thoma/organum-data/reader}
EXIT=$D/fig1b.exit
LOG=$D/fig1b.log
mkdir -p "$D"
rm -f "$EXIT"
done_with() {       # write the exit code so that a crash just after cannot leave half a file
    echo "$TOKEN $1" > "$EXIT.tmp" && sync "$EXIT.tmp" 2>/dev/null; mv "$EXIT.tmp" "$EXIT"; sync 2>/dev/null
    exit "$1"
}
# the OpenRouter key: from the environment, else from ~/.organum-env (one line: export OPENROUTER_API_KEY=...; chmod 600)
if [ -z "${OPENROUTER_API_KEY:-}" ] && [ -f "$HOME/.organum-env" ]; then . "$HOME/.organum-env"; fi
if [ -z "${OPENROUTER_API_KEY:-}" ]; then echo "$(date -Is) no OPENROUTER_API_KEY" >> "$LOG"; done_with 4; fi
# another reader of this run must not be going (a second supervisor, or a hand launch)
if pgrep -f '[r]ead\.py --run fig1b ' > /dev/null; then echo "$(date -Is) another fig1b read is running" >> "$LOG"; done_with 5; fi
# memory and disk every 5 minutes, for as long as this launch lives
( while sleep 300; do echo "$(date -Is) $(grep MemAvailable /proc/meminfo) / $(df -BG --output=avail "$D" | tail -1)"; done ) >> "$D/mem.log" 2>&1 &
MEM=$!
echo "$(date -Is) launch" >> "$LOG"
if [ -n "${FIG1B_READ:-}" ]; then          # tests only
    bash -c "$FIG1B_READ" >> "$LOG" 2>&1
else
    cd "$R/reader" && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN PATH="$HOME/.elan/bin:/usr/local/bin:/usr/bin:/bin" \
        READER_CLAUDE=/home/thoma/organum-data/claude-2.1.353/claude OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        python3 read.py --run fig1b --papers "$R/test-1b.json" --route sub --grow --full --join both \
        --headline-max-usd "${FIG1B_CAP:-80}" --real --frozen "$R/frozen-1b.json" >> "$LOG" 2>&1
fi
rc=$?
kill "$MEM" 2>/dev/null
echo "$(date -Is) read.py exited $rc" >> "$LOG"
done_with "$rc"
