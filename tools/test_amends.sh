#!/bin/sh
# POOR standing and Lady Zill (docs/QUESTS.md 1, 3): the free job each person
# asks for, each kind done (credits, a parcel, creatures, pirates), no last
# day, given up for nothing; what goes missing on leaving Lady Zill's port, how
# often and never what; more encounters while she's in a temper.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OK=1
for PART in amends theft grudge8 grudge3; do
  OUT=$(PART=$PART "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/amendstest.lua" -skip_gameinfo -nomouse ${SNAP:+-snapshot_directory "$SNAP"} 2>&1 | grep -E "^amends|^result|rror")
  echo "$OUT" | grep -v "^result"
  echo "$OUT" | grep -q "^result 1" || OK=0
done
[ $OK = 1 ] && echo "amends test: PASS" || { echo "amends test: FAIL"; exit 1; }
