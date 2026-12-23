#!/bin/sh
# The TALK tab (talk.asm, words.asm, quest.asm): at each of the 11 ports the
# right person, their name, title and words as story/people.txt has them, by
# standing (each level, and the points either side of it); the portrait in
# its display lists, its rows' holey DMA off, and on again after; back to
# the port's next tab, the bank's at home, TRADE elsewhere.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OUT=$(PEOPLE="$ROOT/story/people.txt" "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
  -autoboot_script "$ROOT/tools/emu/talktest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "^talk|^result")
echo "$OUT" | grep -v "^result"
echo "$OUT" | grep -q "^result 1" && echo "talk test: PASS" || { echo "talk test: FAIL"; exit 1; }
