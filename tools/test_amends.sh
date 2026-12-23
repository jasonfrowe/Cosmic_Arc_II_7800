#!/bin/sh
# POOR standing and Lady Zill (docs/QUESTS.md 1, 3): the free job each person
# asks for, each kind done (credits, a parcel, creatures, pirates), no last
# day, given up for nothing; what goes missing on leaving Lady Zill's port, how
# often and never what; more encounters while she's in a temper.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT
OK=1
PARTS="amends theft grudge8 grudge3"
for PART in $PARTS; do                  # (side by side: they share nothing)
  PART=$PART "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/amendstest.lua" -skip_gameinfo -nomouse ${SNAP:+-snapshot_directory "$SNAP/$PART"} > "$TMP/$PART" 2>&1 &
done
wait
for PART in $PARTS; do
  grep -E "^amends|rror" "$TMP/$PART"
  grep -q "^result 1" "$TMP/$PART" || OK=0
done
[ $OK = 1 ] && echo "amends test: PASS" || { echo "amends test: FAIL"; exit 1; }
