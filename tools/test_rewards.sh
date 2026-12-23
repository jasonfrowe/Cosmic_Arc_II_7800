#!/bin/sh
# What standing's worth (docs/QUESTS.md 3): each person's favour once they're
# TRUSTED, and not before; a FRIEND's keepsake, once, three with a hull upgrade;
# the KEEPSAKES achievement, on the fifth row of its screen.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
export PEOPLE="$ROOT/story/people.txt"
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT
OK=1
PARTS="gifts favours nebula8 nebula14 depart8 depart14 pay8 pay14"
for PART in $PARTS; do                  # (side by side: they share nothing)
  PART=$PART "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/rewardstest.lua" -skip_gameinfo -nomouse ${SNAP:+-snapshot_directory "$SNAP/$PART"} > "$TMP/$PART" 2>&1 &
done
wait
for PART in $PARTS; do
  grep -E "^rewards|rror" "$TMP/$PART"
  grep -q "^result 1" "$TMP/$PART" || OK=0
done
[ $OK = 1 ] && echo "rewards test: PASS" || { echo "rewards test: FAIL"; exit 1; }
