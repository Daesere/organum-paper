#!/bin/bash
# case.sh NAME DEATHS KILLAFTER MAXRESTARTS READCMD [stale]
set -u
export SV=/tmp/sv/state-$1 FIG1B_DATA=/tmp/sv/data-$1 FIG1B_READ="$5"
rm -rf $SV $FIG1B_DATA; mkdir -p $SV $FIG1B_DATA
echo $2 > $SV/deaths; echo $3 > $SV/killafter
[ "${6:-}" = stale ] && echo "oldlaunch 0" > $FIG1B_DATA/fig1b.exit
export OPENROUTER_API_KEY=stand-in
cp /home/user/organum-paper/benchmarks/reader/supervise/fig1b-supervise.ps1 /tmp/sv/sup-$1.ps1
/tmp/pwsh/pwsh -NoProfile -File /tmp/sv/sup-$1.ps1 -Wsl /tmp/sv/wsl.exe -MaxRestarts $4 -WaitSeconds 1 \
   -RunScript /home/user/organum-paper/benchmarks/reader/supervise/fig1b-run.sh -ExitFile $FIG1B_DATA/fig1b.exit -User x > /tmp/sv/out-$1.txt 2>&1
rc=$?
echo "$1: supervisor exit $rc, launches $(wc -l < $SV/launches 2>/dev/null || echo 0)"
