#!/bin/sh
# Gunships park soon after coming in, on their own side of the Ark.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OUT=$("$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
  -autoboot_script "$ROOT/tools/emu/gunshiptest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "^gunship")
echo "$OUT" | grep "^gunship "
echo "$OUT" | sed -n 's/^gunships //p' | awk '{ print "parked " $1 ", on the far side " $2 ", never " $3 ", slowest " $4 " frames"; if ($1 >= 20 && $2 == 0 && $3 == 0 && $4 <= 150) { print "gunship test: PASS"; exit 0 } print "gunship test: FAIL"; exit 1 } END { if (NR == 0) { print "gunship test: FAIL (no results from the emulator)"; exit 1 } }'
