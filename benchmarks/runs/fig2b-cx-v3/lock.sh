#!/usr/bin/env bash
# Locks the Haiku repeat on corrected records (second lock): marks LOCK.md as locked, commits it and pushes it.
# Run from anywhere in the organum-paper repo, on branch claude/fig2b-cx-corrected, with no uncommitted changes.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
R=benchmarks/runs/fig2b-cx-v3
B=claude/fig2b-cx-corrected
[ "$(git rev-parse --abbrev-ref HEAD)" = "$B" ] || { echo "switch to $B first"; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo "uncommitted changes: commit or stash them first"; exit 1; }
grep -q '^Status: READY TO LOCK' $R/LOCK.md || { echo "LOCK.md is not in the ready state"; exit 1; }
want=$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')
[ "$want" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match the hash in LOCK.md"; exit 1; }
sed -i "s/^Status: READY TO LOCK.*/Status: LOCKED by Thomas Lewis, $(date -u +%Y-%m-%dT%H:%MZ)/" $R/LOCK.md
git add $R/LOCK.md
git commit -m "Lock Fig. 2(b) Haiku repeat on corrected records, second lock (pre-registration)"
git push origin HEAD:$B
echo "locked at $(git rev-parse --short HEAD)"
