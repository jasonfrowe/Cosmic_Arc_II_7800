#!/bin/sh
# Creatures' nerve: they take fright more often with the shuttle right down
# on the ground (75% higher up, nearly all at the band's foot), and there
# they dodge to and fro instead of running off, and dodge the beam.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OUT=$("$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
  -autoboot_script "$ROOT/tools/emu/nervetest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "^nerve|^rates")
echo "$OUT" | grep "^nerve"
# rates, three a trial (fright sprint dodge; under the beam: - taken dodged):
# walker 110 132 140 148, runner 110 148, the beam at 110 140 148
echo "$OUT" | sed -n 's/^rates //p' | awk '{
  w110 = $1; w148 = $10; rhs = $14; rhd = $15; rls = $17; rld = $18
  b110t = $20; b110d = $21; b140d = $24; b148d = $27
  if (w110 >= 60 && w110 <= 90 && w148 >= 95 && rhs >= 50 && rhd == 0 && rls == 0 && rld >= 90 &&
      b110t >= 80 && b110d == 0 && b140d >= 15 && b140d <= 50 && b148d >= 55) { print "nerve test: PASS"; exit 0 }
  print "nerve test: FAIL"; exit 1 } END { if (NR == 0) { print "nerve test: FAIL (no results from the emulator)"; exit 1 } }'
