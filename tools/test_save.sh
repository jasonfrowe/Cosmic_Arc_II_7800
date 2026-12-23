#!/bin/sh
# Saved voyages on the SaveKey (save.asm, voyages.asm): seven runs of the
# emulator on one nvram directory (a power cycle between each): a voyage
# saved on docking; its summary and Continue; the people's chunk broken, then
# absent (saved by 1.0): the voyage loads, everyone a stranger; a broken byte reads as damaged,
# cleared; cleared for good, and back to the title (tools/emu/savetest.lua).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
NV=$(mktemp -d)
trap 'rm -rf "$NV"' EXIT
cd "$(dirname "$A7800")"
ok=1
for PHASE in A B G E F C D; do
  if [ $PHASE = G ]; then
    # slot 1's people as the quests branch first saved them: version 1
    python3 -c "
import sys; p=sys.argv[1]; b=bytearray(open(p,'rb').read()); q=b[0x7580:0x75B0]; q[1]=1; c0=c1=0
for x in range(47,3,-1): c0=(c0+q[x])&255; c1=(c1+c0)&255
q[2],q[3]=c0,c1; b[0x7580:0x75B0]=q; open(p,'wb').write(b)" "$NV/a7800/joy2_savekey" || ok=0
  fi
  if [ $PHASE = E ]; then
    # break a byte of slot 1's people ($7400 + $18A)
    python3 -c "import sys; p=sys.argv[1]; b=bytearray(open(p,'rb').read()); b[0x758A]^=0x55; open(p,'wb').write(b)" "$NV/a7800/joy2_savekey" || ok=0
  fi
  if [ $PHASE = F ]; then
    python3 -c "import sys; p=sys.argv[1]; b=bytearray(open(p,'rb').read()); b[0x7580:0x75C0]=b'\xff'*64; open(p,'wb').write(b)" "$NV/a7800/joy2_savekey" || ok=0
  fi
  if [ $PHASE = C ]; then
    # break a byte of slot 1's galaxy ($7400 + $90)
    python3 -c "import sys; p=sys.argv[1]; b=bytearray(open(p,'rb').read()); b[0x7490]^=0x55; open(p,'wb').write(b)" "$NV/a7800/joy2_savekey" || ok=0
  fi
  OUT=$(PHASE=$PHASE "$A7800" a7800 -cart "$ROOT/build/cosmicarc.a78" -joy2 savekey -nvram_directory "$NV" \
    -video none -sound none -nothrottle -autoboot_script "$ROOT/tools/emu/savetest.lua" -skip_gameinfo -nomouse 2>&1 | grep -E "^save|^result")
  echo "$OUT" | grep -v "^result"
  echo "$OUT" | grep -q "^result 1" || ok=0
done
[ $ok = 1 ] && echo "save test: PASS" || { echo "save test: FAIL"; exit 1; }
