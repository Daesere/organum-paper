#!/usr/bin/env bash
# Locks the overseer test: marks LOCK.md as locked, commits it and pushes it. Safe to run again after a failed push.
set -euo pipefail
cd "$(dirname "$0")/../../.."
R=benchmarks/runs/adversary; B=claude/project-thread-y3qyim
[ "$(git rev-parse --abbrev-ref HEAD)" = "$B" ] || { echo "switch to $B first"; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo "uncommitted changes: stop and report them"; exit 1; }
[ "$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match LOCK.md"; exit 1; }
if grep -q '^Status: READY TO LOCK' $R/LOCK.md; then
  sed -i "s/^Status: READY TO LOCK.*/Status: LOCKED by Thomas Lewis, $(date -u +%Y-%m-%dT%H:%MZ)/" $R/LOCK.md
  git add $R/LOCK.md
  git commit -q -m "Lock the overseer test (pre-registration)"
fi
grep -q '^Status: LOCKED' $R/LOCK.md || { echo "LOCK.md is not in the ready state"; exit 1; }
git push origin $B
echo "locked at $(git log -1 --format=%h -- $R/LOCK.md)"
