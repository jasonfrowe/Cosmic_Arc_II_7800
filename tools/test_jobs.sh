#!/bin/sh
# Jobs (quest.asm, jobs.asm, words.asm; docs/QUESTS.md 2): what each of the 11
# offers over several eras and standings (the port or kinds, the time by the
# shortest route, worked out again here, the pay; the same when asked twice);
# taking one, no room, a parcel delivered on docking, specimens handed over,
# giving up, too late; standing with all concerned; the BOUNTY tab's mark.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
OUT=$("$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -video none -sound none -nothrottle \
  -autoboot_script "$ROOT/tools/emu/jobtest.lua" -skip_gameinfo -nomouse ${SNAP:+-snapshot_directory "$SNAP"} 2>&1 | grep -E "^job|^result|rror")
echo "$OUT" | grep -v "^result"
echo "$OUT" | grep -q "^result 1" && echo "jobs test: PASS" || { echo "jobs test: FAIL"; exit 1; }
