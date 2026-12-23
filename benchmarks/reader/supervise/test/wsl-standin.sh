#!/bin/bash
# stand-in for wsl.exe: deaths and boot delays are set in $SV/deaths, $SV/down, $SV/killafter
SV=${SV:-/tmp/sv/state}
while [ $# -gt 0 ]; do case "$1" in -d|-u) shift 2;; --) shift; break;; *) break;; esac; done
if [ -f "$SV/down" ] && [ "$(cat $SV/down)" -gt 0 ]; then echo $(( $(cat $SV/down) - 1 )) > "$SV/down"; exit 1; fi
if [ "$1" = bash ] && [ -f "$SV/deaths" ] && [ "$(cat $SV/deaths)" -gt 0 ]; then
    echo $(( $(cat $SV/deaths) - 1 )) > "$SV/deaths"
    echo 2 > "$SV/down"
    if [ "$(cat $SV/killafter 2>/dev/null || echo 1.5)" = before ]; then exit 1; fi    # died before the script started
    rm -f "$SV/pgid"
    setsid bash -c 'echo $$ > "$0/pgid"; exec "$@"' "$SV" "$@" &
    sleep "$(cat $SV/killafter 2>/dev/null || echo 1.5)"
    kill -9 -- -"$(cat $SV/pgid)" 2>/dev/null; wait 2>/dev/null
    echo "launch $(date +%s)" >> "$SV/launches"
    exit 1
fi
[ "$1" = bash ] && echo "launch $(date +%s)" >> "$SV/launches"
exec "$@"
