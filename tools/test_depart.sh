#!/bin/sh
# Leaving a port (or planet) in a dangerous sector: an encounter some of the
# time, its wave set by the jumps back to safe space,
# to 6; always 7 in sectors 62-64 (DEEP RAID), and nowhere else.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OK=1
# (sector - 1, jumps to safe space, the lowest and highest wave)
for c in "40 5 5 6" "40 9 6 6" "60 8 6 6" "61 9 7 7" "63 3 7 7"; do
  set -- $c
  OUT=$(SEC=$1 JUMPS=$2 LO=$3 HI=$4 "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/departtest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "departures|^result")
  echo "$OUT" | grep -v "^result"
  echo "$OUT" | grep -q "^result 1" || OK=0
done
[ $OK = 1 ] && echo "depart test: PASS" || { echo "depart test: FAIL"; exit 1; }
