# Handoff: 2026-12-23

## Where things stand
- **2.0 is released** (2026-12-23): `quests` merged into `main`, tag `v2.0`, a draft
  GitHub release with the ROM and the manual (for the user to publish), and the web
  versions (GitHub Pages, from `main`, and jasonrowe.org/Atari7800).
- All 34 tests pass. Every page of the manual (24, was 20) has been looked at.
- Seen on the user's 7800 and TV: the opening (no flicker, good colours), starting and
  loading voyages, 1.0 voyages from a SaveKey, the holds count on a planet.

## New since 1.0 (`docs/QUESTS.md`, `docs/STORY.md`)
- **The TALK tab:** 11 people, a portrait each, words by standing.
- **Jobs:** specimens and parcels, one at a time, with deadlines. They move standing
  with the person, their opposite number and who a parcel is for.
- **Amends:** someone in POOR standing asks for one free job, which mends it.
- **Lady Zill** steals now and then as you leave her port, and sends pirates while she's
  in a temper, or while you carry the Relic and she wants it.
- **Favours and keepsakes**, and KEEPSAKES, the 17th achievement.
- **The story:** six chapters, a false ending and a true one, THE ARK (the 18th). The
  Relic is sold only if asked, not by docking.
- **The opening:** the vault, the stolen Ark, Oma Brisk's advice; button 2 skips. A new
  voyage starts docked at her port. The five pictures and the portraits are the user's.
- **The holds on a planet:** used and all, at the end of the bottom line.
- **Fixed:** one galaxy in four had no blinker planet (PAIRS and SURVEY couldn't be
  earned; saved voyages are put right too); scrambled screens between modes.
- Voyages saved in 1.0 load, everyone a stranger and the story not begun.

## Still to look at
On a real 7800, not reported on yet:
1. The endings' pictures (the same screen as the opening's, which is fine).
2. TALK: the portraits (320C beside 320A), and the pink creatures' colour, changed
   mid-screen (`art/faces/colours.txt` overrides the palette).

A playtest, for the numbers (`jb_parcel`, `jb_spec` in `jobs.asm`; `qj_done` in
`quest.asm`): the pay beside trading, the deadlines, how fast standing moves, Lady
Zill's thefts, the favours, the lens's price. Is what to do next clear?

Decided: Oma Brisk's first job can be a long one, just after she's said to look round
first. Her offers change with every visit, so it stays as it is.

## The next release
1. Merge into `main` and push: that redeploys GitHub Pages.
2. Tag it, and a GitHub release with `build/cosmicarc.a78` (not `test.a78`, which has no
   opening) and the manual.
3. jasonrowe.org: `~/Software/js7800_astrocart/player/publish.sh <this repo>`, which
   builds the committed HEAD.

## ROM left (last build)
Bank 1 0.6K, 2 1.3K and 3 1.7K before $A000 (the opening's pictures after), 4 0.4K
after the port code (and about 1.2K before the font), 6 4.1K, 7 4.2K, 8 about 3.3K of
code. Banks 5 and 9 are full. Banks 1 and 4 are getting tight: put what can be there
in 7. `quest.asm`'s saved block is full.

## Also open (ROADMAP.md)
- What moves in the pictures (`art/story/README.md`), not begun
- Rank and high scores; more upgrades and scanners; the carrier; more species
- A starport tune and an ending tune; practice modes on the title
- Hardware: MARIA's time on the 40-column rows, the map's colours on a TV
- Reserve $7400-$79FF in AtariAge's SaveKey address list

## Before changing anything
Run `tools/build.sh`, then the whole test suite (CLAUDE.md has the command).
