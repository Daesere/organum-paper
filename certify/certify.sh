#!/usr/bin/env bash
# The author reads the five statements that carry the paper and says whether each Lean asks for what its words say.
# Run it in a terminal of your own. It asks five times, and keeps each yes in challenges/. Anything but "yes" stops it;
# run it again to go on from there.   ./certify.sh          ./certify.sh check   says what is certified
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
cp ../Lewis2026.lean ../PaperClaims.lean ../PaperLogic.lean ../lean-toolchain ../lake-manifest.json .
# a fixed version of the tool, run without installing it, so that the version the loop tests need stays in place
tool() { uvx --python 3.11 --from "git+https://github.com/organum-lean/organum-tool@d618c06" organum "$@"; }
if [ "${1:-}" = check ]; then tool check; exit; fi
for s in Loop.ByConstruction OrganisationInside CanBeBuiltOn CorrectionsReachOnlyNamed InPractice; do
  if [ -f "challenges/PaperClaims.$s.json" ] || [ -f "challenges/PaperLogic.$s.json" ]; then echo "$s: certified already"; continue; fi
  printf '\n======== %s ========\n' "$s"
  tool certify "$s"
done
echo "All five are certified."
