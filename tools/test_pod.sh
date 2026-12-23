#!/bin/sh
# The Ark lost: the escape pod, home in a new Ark, a tenth of the credits, three in
# four of the upgrades, the bank kept; once with a job in hand: lost too.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OK=1
for hh in "0 0" "1 1" "4 2 1" "5 2" "30 2" "4 2 2"; do
  set -- $hh
  OUT=$(HULL=$1 HOLDS=$2 JOB=$3 "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/podtest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "^pod|^result")
  echo "$OUT" | grep -v "^result"
  echo "$OUT" | grep -q "^result 1" || OK=0
done
[ $OK = 1 ] && echo "pod test: PASS" || { echo "pod test: FAIL"; exit 1; }
