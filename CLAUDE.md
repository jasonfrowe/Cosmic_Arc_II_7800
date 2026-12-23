# Cosmic Arc II: Alpha Ro Cluster (Atari 7800)

A trading, exploration and arcade game (7800basic for the flow, 6502 assembly
for the engines) for the AstroCart V4: its math unit and two POKEYs. Released
as 1.0 on 2026-11-28 and 2.0 on 2026-12-23.

Read before changing things:
- `docs/DESIGN.md`: the game's rules. The "as built" sections (3.2b, 3.6b, 4.x,
  5.0, 6.1b, 6.1c, 6.5b, 7.5b) win over the older draft text around them.
- `docs/ENGINE.md`: banks, the RAM map, the frame's budget, pitfalls.
- `docs/QUESTS.md`: people, standing and quests (all built; its section 8 is what's not).
- `docs/STORY.md`: the chapters and the endings.
- `docs/ROADMAP.md`: what's done and open. `HANDOFF.md`: where things stand now.

## Build / run / test
```sh
tools/build.sh                 # -> build/cosmicarc.a78 (seconds; needs wasmtime, Python 3)
tools/play.sh                  # play it in the a7800 fork, SaveKey in port 2
tools/test_port.sh             # one headless test; prints PASS or FAIL
ls tools/test_*.sh | xargs -n1 -P6 sh        # all of them, six at a time
INPUTS="300-305:P1 Button 1" tools/snap.sh build/test.a78 OUTDIR 400,600   # screenshots
.venv/bin/python tools/make_manual.py [--shots]   # the manual's PDF
```
- `build/test.a78` is the same ROM without the opening (one byte): tests run on it.
- `build/work` is shared: never run two builds at once, or build while tests run.
- `build/` and `src/gen/` are not committed.
- `tools/gfx.py` (art) and `make_manual.py` need Pillow in `.venv` (set up on this
  laptop 2026-12-23; not committed). The PNGs are committed, so the build doesn't need it.
- The build prints the ROM left in each bank: check it after every change.
- "Branch out of range": run `tools/fixbranches.py`, then build again.

## The emulator
Our a7800 fork: `../a7800`, branch `cordic` (`~/Software/a7800` is a symlink to
it; `A7800=path` overrides). Stock a7800 won't do: the fork adds the math unit,
the second POKEY at $0440, the SaveKey, and truly headless `-video none`.
- Tests are Lua (`tools/emu/*.lua`): scripted inputs, RAM peeks and pokes by
  address. If you move a variable, search the Lua for its address.
- It doesn't limit MARIA's DMA, so sprites that vanish on the console look fine
  here. Say when something still needs checking on hardware.

## Layout
- `src/cosmicarc.bas`: title, main loops, mode changes, the escape scene
- `src/asm/`: `space` `fighter` `pirates` (deep space), `surface` (planets),
  `sector` (galaxy, map, travel), `port` (starports), `achieve` `voyages`
  (close-up, achievements, voyage screen), `text40` (40-column screens),
  `save` `savekey`, `sound`, `common` (shared by modes)
- `quest` (standing, the job in hand, their save chunk), `jobs` (what's offered, bank 4), `talk` (the TALK screen, bank 8), `words`, `story` (bank 7), `scene` (the opening's and endings' pictures, bank 1)
- `story/people.txt` (what people say), `story/story.txt` (the story), `art/story/*.png` (its pictures), `art/faces/*.png` (portraits: QUESTS.md 5)
- `tools/gfx.py`, `music.py`, `planet.py`, `people.py`, `faces.py`, `story.py`, `scenes.py` generate `src/gfx` and
  `src/gen`: edit the tool or its source
- `docs/manual/`, `web/game.json` (the browser player)

## Rules that bite
- 144K, 9 banks of 16K. 1 ($4000) and 9 ($C000) are fixed; 2 deep space, 3 planet (and a picture of the opening's each),
  4 map and ports, 6 close-up and voyages, 5 the endings' pictures, 7 people's words and the story, 8 TALK and portraits.
  Bank 9 is full.
- **Play switches no banks**, only a change of mode does: a switch is a 16K copy
  on the AstroCart and caused rare crashes. The NMI's code and data stay in a
  fixed bank. No calls between switched banks (`tools/bankcheck.py`).
  `gosub blank` (a black screen) before the switch, or the old screen scrambles.
- RAM is reused by mode, so check ENGINE.md's RAM table before taking a byte.
- Saves (`save.asm`): 384 bytes of each 512-byte slot, then the
  people's 48 with their own checksum. Another `SL_VER` reads as
  DAMAGED: a layout change must still load version 1 voyages.
- No `SUBROUTINE` in our assembly; don't reuse 7800basic's one-letter names.
- Random numbers come only from the math unit (`M_RND`, with `LDA abs`).
- Text is ASCII 32-95, code (c - 32) * 2. Map and port screens: 40 x 12, 320A.

## Conventions
- Keep DESIGN.md, ENGINE.md, ROADMAP.md, README, the manual and `web/game.json`
  in step with behaviour. New behaviour gets a `tools/test_*.sh`.
- Quest work goes on the `quests` branch: commit and push it regularly. `main` is
  the released game; merge only when the user says so.
- Commit messages: plain English, saying what the game now does.
- Link the public cart repo (github.com/jasonfrowe/Atari_AstroCart_v4), never
  the private V4 dev repos.
- Pushing `main` redeploys the GitHub Pages player. jasonrowe.org/Atari7800 is
  separate: `~/Software/js7800_astrocart/player/publish.sh` builds the committed HEAD.
