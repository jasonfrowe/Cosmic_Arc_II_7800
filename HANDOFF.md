# Handoff: 2026-12-23

## Where things stand
- 1.0 is out (2026-11-28), with a playtest round on 2026-11-30. `main` was
  clean and level with GitHub when the branch was made.
- Work now goes on the **`quests`** branch, pushed regularly; `main` stays as released.
- Since then, only the blinker fix below has changed the game.
- Played on the web: GitHub Pages (from `main`) and jasonrowe.org/Atari7800.

## ROM left (last build)
Bank 1 2.5K, 2 9.5K, 3 9.9K, 4 1.1K after the port code (ENGINE.md: a gap of
about 4.7K more before the font), 6 4.1K. Banks 5, 7 and 8 are empty (16K
each). Bank 9 (graphics) is full.

## Next: quests (designed in draft, not built)
**`docs/QUESTS.md`** has the draft: standing, jobs, the cast of 11, the story and
its ending, the TALK screen, the order of work, and what's still open. The user
is making concept art for the portraits; use placeholders until then.

**Done first (2026-12-23):** about one galaxy in four had no blinker planet, so
PAIRS and SURVEY couldn't be earned. `gx_blink` (sector.asm) makes sure of one each
time the map is entered, so saved voyages are repaired too. The web versions still
have the bug until the branch is merged to `main` and published.

What the code already allows:
- **Time**: the stardate (`gs_date`) goes up one a warp. Landing, docking and
  encounters cost none, so a time window is a number of warps.
- **Creatures**: six kinds, held as a count of each (`gs_stasis`), and they take
  holds. Which kinds a planet has goes by its level (`pl_kbase`). Blinkers are
  too rare to ask for.
- **RAM**: 7800basic's `var0`-`var99` (`$0140`-`$01A3`, the foot of the stack
  page) are unused. A pattern written there survived the journey, port and leave
  tests (map, deep space, planet, port), so a quest can live there in every mode.
- **Saves**: each slot has 128 spare bytes (`$180`-`$1FF`). A quest chunk with
  its own mark and checksum could leave `SL_VER` at 1: an old voyage would load
  with no quest. A new voyage has to clear it.
- **Screen**: starports are tabs (`pt_tab`, `pt_ntab`). The text won't fit bank
  4, so talking wants its own screen in bank 7, with a copy of the 40-column
  font, as bank 6 has. A change of screen may switch banks.
- **Holds**: a parcel that takes room is a change to `pt_holdused` (common.asm).
- **The Ark lost** (`gx_lost`) empties the holds: it has to settle a quest too.

## Also open (ROADMAP.md, "After 1.0")
- Rank and high scores (the ending is in QUESTS.md; the star's collapse is dropped)
- More upgrades and scanners; the carrier; 24 species (there are six kinds)
- A starport tune and an ending tune; practice modes on the title
- Hardware checks: MARIA's time on the 40-column rows, the map's colours on a TV
- Reserve $7400-$79FF in AtariAge's SaveKey address list

## Before changing anything
Run `tools/build.sh`, then the whole test suite (CLAUDE.md has the command).
