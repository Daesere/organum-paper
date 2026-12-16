#!/bin/sh
# MAT-READ-8e0 follow-up: outside reader on P1, then block, reader A and outside reader for each new paper (back to back: warm cache).
cd "$(dirname "$0")"
sub() { env -u ANTHROPIC_API_KEY ORG_ROUTE=sub PAPER="$1" python3 -u "$2" $3 2>&1 | grep -v 'SUB COMMAND'; }
echo "== P1"; PAPER=P1 python3 -u readB8e.py ds
for p in 2104.11431 2102.02401 2106.01829; do
  echo "== $p"; sub $p block8e.py; sub $p readA8e.py; PAPER=$p python3 -u readB8e.py ds
done
echo DONE
