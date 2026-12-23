# Handoff: 2026-12-23

## Where things stand
- 1.0 is out (2026-11-28), with a playtest round on 2026-11-30. `main` was
  clean and level with GitHub when the branch was made.
- Work now goes on the **`quests`** branch, pushed regularly; `main` stays as released.
- Played on the web: GitHub Pages (from `main`) and jasonrowe.org/Atari7800.

## ROM left (last build)
Bank 1 0.6K, 2 1.3K and 3 1.7K before $A000 (the opening's pictures after), 4 0.4K after the port code (and about 1.2K before the
font), 6 4.1K, 7 4.2K, 8 about 3.3K of code. Banks 5 and 9 are full.
Banks 1 and 4 are getting tight: put what can be there in 7.

## Quests (`docs/QUESTS.md`: the design and the order of work)
Built:
- **Blinkers:** about one galaxy in four had no blinker planet, so PAIRS and SURVEY
  couldn't be earned. `gx_blink` makes sure of one, in saved voyages too. The web
  versions still have the bug until the branch is merged and published.
- **The TALK tab:** 11 people, a portrait each, words by standing.
- **Paid jobs:** specimens and parcels, one at a time, with deadlines; they move
  standing with the person, their opposite number and who a parcel is for.

- **Amends:** someone in POOR standing asks for one free job, which mends it.
- **Lady Zill** steals now and then as you leave her port; while she's in a temper
  encounters are 30 points likelier outside safe space.
- **Favours and keepsakes:** a TRUSTED person's favour, a FRIEND's keepsake (three with a
  hull upgrade), and KEEPSAKES, the 17th achievement, for all 11.

- **The story** (`docs/STORY.md`): six chapters on the TALK screen, the false ending and
  the true one, THE ARK. The Relic is no longer sold by docking.
- **The opening:** a new voyage starts with the vault, the stolen Ark and Oma Brisk's
  advice (button 2 skips), docked at her port.
  All five pictures are the user's (2026-12-23).
- **Scrambled screens between modes** fixed (`gosub blank`, ENGINE.md: banks). Released 1.0
  on `main` still has them.

Next: a playtest of the story, what moves in the pictures (`art/story/README.md`, not
begun), then the manual.

First playtest (2026-12-23): the pay is good beside trading, fine for now; specimens'
deadlines were short (longer now); standing moved too fast (about half as fast now);
offers now change with every visit. To play again: are those right?
The numbers are in `jobs.asm` (`jb_parcel`, `jb_spec`) and `qj_done` (quest.asm).

The portraits are the user's (`art/faces`; the originals were made in `~/temp`).
The rules for changing one are in QUESTS.md section 5.

Not yet seen on hardware: the TALK screen (320C beside 320A text, holey DMA off for
rows 1-8, a colour changed mid-screen for pink creatures). Check the portraits' colours on a TV
too: they were matched to the emulator's palette (`art/faces/colours.txt` overrides).

The manual needs the TALK tab, the people, standing and jobs once they're settled.

`quest.asm`'s saved block is full.

## Also open (ROADMAP.md, "After 1.0")
- Rank and high scores (the ending is in QUESTS.md; the star's collapse is dropped)
- More upgrades and scanners; the carrier; 24 species (there are six kinds)
- A starport tune and an ending tune; practice modes on the title
- Hardware checks: MARIA's time on the 40-column rows, the map's colours on a TV
- Reserve $7400-$79FF in AtariAge's SaveKey address list

## Before changing anything
Run `tools/build.sh`, then the whole test suite (CLAUDE.md has the command).
