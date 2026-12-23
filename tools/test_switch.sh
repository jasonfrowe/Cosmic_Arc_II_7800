#!/bin/sh
# No scrambled screens between modes: the frame a bank changes in has to be
# black (what was showing is drawn from the bank that's gone, and from RAM
# that's being reused), with a SaveKey in, whose reads and writes are slow.
# Not looked at: the title to the voyages (the title's art is in a fixed bank).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
cd "$(dirname "$A7800")"
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT
run() {                                 # run N, ROM, the SaveKey's folder
  RUN=$1 "$A7800" a7800 -cart "$ROOT/build/$2.a78" -joy2 savekey -nvram_directory "$TMP/$3" \
    -video none -sound none -nothrottle -seconds_to_run 120 -snapshot_directory "$TMP/$1" \
    -autoboot_script "$ROOT/tools/emu/switchtest.lua" -skip_gameinfo -nomouse > "$TMP/log$1" 2>&1
}
run 3 cosmicarc nv3 &                   # (the opening: the ROM as it is)
run 1 test nv; run 2 test nv            # (2 continues 1's voyage)
wait
python3 - "$ROOT/tools" "$TMP" <<'P'
import sys
from pathlib import Path
sys.path.insert(0, sys.argv[1])
import faces
tmp, bad, seen = Path(sys.argv[2]), 0, []
WANT = {1: [(6, 4)], 2: [(6, 2), (2, 4), (4, 7), (4, 2), (2, 4), (4, 3), (3, 4)], 3: [(4, 2), (2, 4), (4, 7)]}
for run, want in WANT.items():
    shots = sorted((tmp / str(run)).glob("a7800/*.png"))
    got = [tuple(map(int, ln.split()[1:])) for ln in (tmp / f"log{run}").read_text(errors="replace").splitlines() if ln.startswith("switch ")]
    left = list(want)
    for a, b, k in got:
        if left and (a, b) == left[0]:
            left.pop(0)
            seen.append(f"{a}-{b}")
            px = [max(q[:3]) for row in faces.read_png(shots[k])[20:232] for q in row]
            if max(px) > 0 and (a, b) not in ((4, 3), (3, 4)) or len(set(px)) > 2:     # (a planet: its sky's colour)
                print(f"switch: WRONG: bank {a} to {b} (run {run}, shot {k}): something's still on the screen")
                bad += 1
    if left:
        print(f"switch: WRONG: run {run} never got to {left}")
        bad += 1
print("switch: banks " + " ".join(seen))
print("switch test: " + ("FAIL" if bad else "PASS"))
sys.exit(bad > 0)
P
