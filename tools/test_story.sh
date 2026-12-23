#!/bin/sh
# The story (docs/STORY.md): the opening, read and skipped; every chapter in turn, what each waits for, what's
# said; Lady Zill's deals, the false ending and the way back from it; the true
# ending, everyone aboard, THE ARK; the relic sold at a port; her pirates.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
export STORY="$ROOT/story/story.txt"
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT
OK=1
PARTS="opening openingskip story sale odds6r odds7r odds7 odds10r"
for PART in $PARTS; do                  # (side by side: they share nothing)
  ROM=test; case $PART in opening*) ROM=cosmicarc;; esac   # (test.a78 has no opening)
  PART=$PART "$A7800" a7800 -cart "$ROOT/build/$ROM.a78" -video none -sound none -nothrottle \
    -autoboot_script "$ROOT/tools/emu/storytest.lua" -skip_gameinfo -nomouse -seconds_to_run 600 ${SNAP:+-snapshot_directory "$SNAP/$PART"} > "$TMP/$PART" 2>&1 &
done
wait
for PART in $PARTS; do
  grep -E "^story|rror" "$TMP/$PART"
  grep -q "^result 1" "$TMP/$PART" || OK=0
done
[ $OK = 1 ] && echo "story test: PASS" || { echo "story test: FAIL"; exit 1; }
