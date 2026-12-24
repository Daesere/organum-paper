#!/usr/bin/env bash
# The locked run with more tasks at once:  run-wide.sh [TASKS AT ONCE, 8 if not given]
# It is run.sh, with every check it makes, and one option added to its last line. Stop any earlier start first.
set -euo pipefail
cd "$(dirname "$0")"
N=${1:-8}
if pgrep -f 'adversary\.py run ' > /dev/null; then echo "the run is still going: stop it first"; exit 1; fi
sleep 30                       # a Lean check left over from the stopped run ends by itself
sed "s|^exec python3 -B adversary.py run .*|& --workers $N|" run.sh > .run-wide-copy.sh
[ "$(diff run.sh .run-wide-copy.sh | grep -c '^>')" = 1 ] || { echo "run.sh is not as expected"; exit 1; }
echo "$(date -Is) starting with $N tasks at once"
exec bash ./.run-wide-copy.sh run
