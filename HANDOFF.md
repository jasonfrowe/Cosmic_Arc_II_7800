# Handoff: 2026-12-23

## Where things stand
- 1.0 is out (2026-11-28), with a playtest round on 2026-11-30. `main` was
  clean and level with GitHub when the branch was made.
- Work now goes on the **`quests`** branch, pushed regularly; `main` stays as released.
- Played on the web: GitHub Pages (from `main`) and jasonrowe.org/Atari7800.

## ROM left (last build)
Bank 1 2.2K, 2 9.5K, 3 9.9K, 4 1.1K after the port code (and about 4.7K before the
font), 6 4.1K, 7 10.7K, 8 about 3.5K of code. Bank 5 is empty. Bank 9 is full.

## Quests (`docs/QUESTS.md`: the design and the order of work)
Built:
- **Blinkers:** about one galaxy in four had no blinker planet, so PAIRS and SURVEY
  couldn't be earned. `gx_blink` makes sure of one, in saved voyages too. The web
  versions still have the bug until the branch is merged and published.
- **The TALK tab:** 11 people, a portrait each, words by standing. Standing is kept
  and saved, but nothing moves it yet.

Next: **jobs** (section 7, step 3): specimens and courier, offers, deadlines, the
good and evil pairs. The logic and words can go in bank 7.

The portraits are the user's (`art/faces`; the originals were made in `~/temp`).
The rules for changing one are in QUESTS.md section 5.

Not yet seen on hardware: the TALK screen (320C beside 320A text, holey DMA off for
its four portrait rows). Check the portraits' colours on a TV
too: they were matched to the emulator's palette (`art/faces/colours.txt` overrides).

The manual needs the TALK tab, the people, standing and jobs once they're settled.

For the jobs:
- **Time**: the stardate (`gs_date`) goes up one a warp and nothing else moves it.
- **Creatures**: a count of each of six kinds (`gs_stasis`), which take holds. A
  planet's kinds go by its level (`pl_kbase`).
- **RAM and save**: 30 bytes spare in `quest.asm`'s block, already saved.
- **Holds**: a parcel that takes room is a change to `pt_holdused` (common.asm).
- **The Ark lost** (`gx_lost`) empties the holds: it has to settle a job too.

## Also open (ROADMAP.md, "After 1.0")
- Rank and high scores (the ending is in QUESTS.md; the star's collapse is dropped)
- More upgrades and scanners; the carrier; 24 species (there are six kinds)
- A starport tune and an ending tune; practice modes on the title
- Hardware checks: MARIA's time on the 40-column rows, the map's colours on a TV
- Reserve $7400-$79FF in AtariAge's SaveKey address list

## Before changing anything
Run `tools/build.sh`, then the whole test suite (CLAUDE.md has the command).
