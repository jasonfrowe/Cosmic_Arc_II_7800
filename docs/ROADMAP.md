# Roadmap

Built as vertical slices, as Gamma Force was: get each mode playable on its own,
then link them together.

## M0: Skeleton ✅ (2026-11-21)
- [x] Build script (vendored 7800basic + asm, from Gamma Force), CMake wrapper, `tools/play.sh` (`-nomouse`), `tools/snap.sh`
- [x] 272K SuperGame layout, `.a78` header: MathUnit (`ACM`), POKEYs $0450 + $0440, SaveKey
- [x] a7800 fork: second POKEY for SuperGame carts; commit the $0440 device change (pushed to `cordic`)
- [x] a7800 fork: SaveKey (24LC256) on port 2
- [x] `src/asm/mathunit.asm` from the FPGA repo's `docs/MATHUNIT.md`
- [x] Boots to a hardware check and plays a dual-POKEY test tune (verified by soloing each POKEY)
- [x] Run the M0 ROM on the real AstroCart (with and without a SaveKey): all OK, both POKEYs
- [x] js7800_astrocart: second POKEY on SuperGame carts (for the browser build; 2026-11-27: the POKEY bit had made banked carts read as flat ones)

## M1: Deep space slice (Mothership) ✅ (2026-11-21)
- [x] Art pipeline: `tools/gfx.py` (ASCII art → 160A PNGs), RP6502-styled Ark and rocks, 160A font from Spacewar's
- [x] Title screen; hardware check behind button 2
- [x] Ark in the centre, 8-way laser along 8 lanes, aim marker, energy bar
- [x] Asteroid waves along the lanes, splitting large → medium → small; explosions; HUD (score, wave, energy)
- [x] `tools/snap.sh` scripted input and an autopilot soak test; holds 60 fps with 9 rocks
- [x] Balance and fire rate checked on hardware
- [x] Fixes from hardware: down diagonals (input), rocks drifting off the diagonal lanes, a bigger Ark (48 x 24) with a fighter bay

## M2: Fighter ✅ (2026-11-21)
- [x] Launch (button 2), fly (16 headings, inertia, down brakes, wraps at the edges), twin blasters, recall (button 2, flies itself home) or fly into the bay to dock
- [x] Tether: drains out, charges docked; run dry and it comes home; damage comes off it too and can destroy it (the Ark builds another)
- [x] Ark auto-turret while the fighter is out (any angle, nearest threat, slow)
- [x] Raiders (circle the Ark, shoot), gunships (park between lanes, launch homing missiles), missiles
- [x] Salvage pods from destroyed pirates: only the fighter picks them up, for Ark energy
- [x] HUD: Ark energy and fighter tether bars
- [x] `snap.lua` fighter autopilot (`AUTOFIGHTER`); all sprites drawn from assembly (`draw.asm`)
- [x] From hardware: the pirate window (small rocks only for 20 s after the first pirate), rocks hurt pirates (who dodge them on the math unit), the fighter docks only with button 2
- [x] From hardware: directional fighter controls; music for the title, rocks and pirates
- [x] From hardware: back to the original waves (8 rounds tried and dropped), plus more rocks when the pirate deadline passes and more pirates (raiders from wave 1, up to 4; gunships from 3, two from 6); every lane the same time to the Ark (`test_arrival.sh`)
- [x] From hardware: more pirates (raiders 2-6, gunships 1-3 from wave 2, 2 s apart; none lost when the slots are full); the rocks' speed capped from wave 4 (2.75 s to the Ark)
- [ ] Tune on hardware: fighter handling, tether rates, turret rate, pirate damage
- [x] Deep space in its own bank (bank 2): bank 1 back to 10.4K free, bank 2 9.7K free

## M3: Planet slice ✅ (2026-11-22)
- [x] Horizontal smooth scroll over a wrapping surface (1024 px, 6.4 screens): `plotmap` with the coarse column, fine x off the left edge (MARIA wraps)
- [x] Shuttle (the saucer): out of the Ark and back up into it to dock and hand over; tractor beam; stun pulse; scanner strip
- [x] Creatures with 6 behaviours (walker, hopper, runner, burrower, glider, blinker) from the RP6502 beasties; ore crates (heavy); turrets on towers (shoot, knock cargo loose); the 60 s clock and the klaxon; every creature delivered: the Ark's energy full
- [x] One biome (bank 3: code and map); after each deep-space wave, a planet
- [x] `tools/test_planet.sh`; `AUTOPLANET`; deep-space tests skip planets (`sp_noplanet`)
- [x] From hardware: turrets destroy the shuttle (8 towers, one always in view); the Ark stays over its own spot; creatures struggle in the beam and react (stun, then beam); the shuttle stops while beaming; the beam always reaches the ground exactly; creatures no longer vanish (MARIA's line time: one ground row)
- [x] `tools/bankcheck.py` in the build
- [x] From hardware: blinkers' jumps (a sign bug), rolling ground, out of energy on a planet ends the game, the Ark comes and goes between scenes, gunships a threat, rocks destroy the saucer, the saucer needs twice the shots
- [x] From hardware: no stun; the shuttle fires like the saucer (button 1), the beam on button 2; shot turrets out 10 s; shot creatures dead; RP6502 docking (inside the Ark; hold down to come out; up the tube and let go to dock); no hiding creatures; catchable without a stun (70-85% in the beam)
- [x] From hardware: bullets outrun the shuttle; the saucer called home is safe; easy docking with the Ark's tunnel (push up near it: in by itself; hold down: out by itself); `test_feel.sh`, `test_recall.sh`
- [x] From hardware: the RP6502 defences (guns that move as one, a screen-wide pulse to dodge) instead of shuttle bullets; both buttons the beam; frame rate held (scanner as characters); `test_defense.sh`
- [x] From hardware: the Ark's doorway twice the shuttle's width, straight up only (no accidental docking); the defences' pace rises with the stage (stage 1: half the old speed, 2.5 s between pulses)
- [x] From hardware: the flight band is the guns' range (never lands: fixes ore rising into the sky); the storm as Cosmic Arc's (klaxon, a rock at the Ark, the Ark's laser when docked); the Ark lower, a short tunnel; the defences' pace by level as the RP6502 game; `test_storm.sh`
- [x] From hardware: the Ark doesn't fire on docking; 10 s from the klaxon to the rock, a slower rock always in sight (and on the scanner); no countdown; creatures react 75%; one thing in the beam; a solid, palette-cycled beam
- [x] From hardware: dock on the move (up-left/up-right, near the ceiling); random pulse gaps over a steady full-band sweep: no safe line (tested at the band's top, middle, foot)
- [x] Polish: twinkling stars (P5's three colours cycled); the Ark waits for the saucer before leaving a cleared wave; pirates leave when the Ark is lost; a planet HUD from new tiles (scanner with ends and markers, creature icons, energy icon, the shuttle's bay, the world's name); six worlds by palette (VERDA, RUBRA, GLACI, UMBRA, ARENA, TOXIS); planet music (D Dorian), the pirates' track when the storm comes; `test_spaceend.sh`
- [x] A planet music track
- [x] From hardware: button 2 drops the cargo (button 1 the beam); ore halves the top speed across; `test_cargo.sh`
- [ ] Tune on hardware: shuttle speed, beam reach, turret danger, creature behaviours

## M4: Sector map (first slice ✅ 2026-11-22)
- [x] Seeded galaxy generator (grid-laid graph, warp bitmasks, rules in DESIGN §3.2); `test_galaxy.sh`
- [x] 40-column 320A screens (bank 4, its font at $A000; sCTRL/sCHARBASE switched)
- [x] Sector view, star chart (what's been seen), fuel, stardate
- [x] Encounter roll → deep space (a wave for the tier); planet sector → land; back to the map; `test_journey.sh`
- [x] Encounters leaving a planet or port; an encounter's strength from the jumps back to safe space; `test_depart.sh`
- [ ] Density / holo scanners (the chart cursor and one-way warps: M4b)
- [x] ~~The star's collapse (the stardate deadline)~~: dropped (2026-12-23), story only

## M4b: Map and menu UI (from the RP6502 port's review, 2026-11-24; DESIGN §3.6b) ✅ (2026-11-24)
- [x] Room: bank 4 had 4.7K free before the font (the build's figure counts only after the port code); no move needed
- [x] Colour in the 40-column screens: up to 10 colour changes a row (`sv_ink`), rows drawn only to their last character; inverse text (the font's odd codes) for bars; a cursor glyph
- [x] A tab bar on every map page (SECTOR / CHART / CLOSE UP / ACHIEVE); button 2 steps through it
- [x] A status panel on every map page (credits, bank, energy coloured by level, holds, manifest) and a help line
- [x] Sector view: each warp's way (N, NE...) and what's known there; one-way warps marked `>` in red; the selected item a gold bar
- [x] Star chart: seen sectors only (a bug showed `?` everywhere: the seen test read the jumps-to-safe bits), each kind in its colour, the Ark gold
- [x] Star chart: a cursor (repeats when held), a panel for the sector under it, fire warps to a sector one jump away (and stays on the chart)
- [x] Close-up chart: boxes in their kind's colour, the Ark's gold, cyan lanes
- [x] Starports in the same frame: a tab bar (TRADE, BOUNTY, SHIPYARD, BANK), the selected line a gold bar, messages in gold
- [x] `test_chart.sh` (ways, one-way, the cursor, chart warps, round the pages); the other map tests pass unchanged
- [ ] Check on hardware: MARIA's time on the 40-column rows (more objects a row now), and how the colours read on a TV

## Music
- [x] Six voices (lead, bass, harmony, pad, drums, hats) on the two POKEYs; the music in its own bank (5)
- [x] Generated songs from RPMegaChopperII's composer (`tools/musicgen`): the map's track; the title's (`skip_intro`: in strong, no build-up)
- [ ] More generated tracks (starport, ending); the hand-written ones redone?

## M5: Starports (first slice ✅ 2026-11-22; economy ✅ 2026-11-22)
- [x] 320A tabbed menus: Commodities, Bio-Bounty, Shipyard (`port.asm`); `test_port.sh`
- [x] Port classes, prices by tier; creatures delivered into stasis, ore into the holds
- [x] Upgrades: the laser's fire rate (deep space), holds, fuel tanks
- [x] Stock and restock with the jumps; bounties fall where a port's had many; fuel and repairs by tier; pirates pay; creatures take holds; kept pairs; planets empty and refill (`test_deplete.sh`)
- [x] The bank (deposits at ports) and the escape pod: the Ark lost, back to sector 1, ship reset, most credits gone (the saucer escaping, as the 2600 game's ending)
- [x] Achievements (16, a 4 x 4 grid of icons filled in as earned) instead of a single win (`achieve.asm`, bank 6; DESIGN.md 6.5b)
- [x] The relic: on one outer-rim planet, heavy (a quarter speed across and up), hinted at ports, 2000 at a port
- [ ] More upgrades (beam width, turret, thrusters, scanners)

- [x] Trade rebalanced (makers sell cheap, takers pay; the rim more); no fuel; crates 5 ore; upgrades x10

## M6: Save / continue (SaveKey ✅ 2026-11-27; DESIGN §7.5b)
- [x] Three save slots on the SaveKey, each its own voyage and achievements (384 bytes, checksummed; damaged slots shown)
- [x] Saved on docking (VOYAGE SAVED), leaving a port, a new voyage, the Ark lost
- [x] The voyage screen after the title: Continue, a new voyage in a slot, clear a slot (confirmed), back to the title; no SaveKey: straight into an unsaved voyage
- [x] `test_save.sh`: saved, power cycled, summary and Continue, a broken byte reads as damaged, cleared
- [ ] Reserve $7400-$79FF in AtariAge's SaveKey address list
- [x] ~~HSC fallback~~: dropped (2026-11-27), SaveKey only
- [x] Checked on hardware (2026-11-27): saves work, no issues

## Playtest round (2026-11-27)
- [x] One-way warps' lanes red on the star chart and the close-up
- [x] Planets two in every five sectors (a playtest had none in sectors 1-30); `test_galaxy.sh` checks it
- [x] A planet's guns: a gentler climb by level (level 5 as fast as level 2 was)
- [x] Our manual (`docs/manual/`: the RP6502 port's booklet rewritten for ours; `tools/make_manual.py` takes the screenshots and prints the PDF)
- [x] js7800_astrocart: banked carts with the second POKEY; a SaveKey kept in the browser's localStorage; the web page (`web/game.json`) and its GitHub Pages workflow, as Super Mega Pinball 7800's
- [x] a7800 fork: headless runs without a window or focus grab on the Mac (App Nap throttled a test to 1.5% CPU): `-video none` uses SDL's dummy driver

## Release 1.0 (2026-11-28)
- [x] The hull to 250 (30 upgrades of +5), 500 each; the holds 1000 each
- [x] Energy gained past 255 caps at the hull's top (a pod on a near-full hull wrapped round)
- [x] The Ark leaves a planet by itself only when every creature and both crates are delivered, and never after the klaxon
- [x] Gunships park on their own side, soon after coming in (they crossed the screen over the Ark); `test_gunship.sh`
- [x] Blinkers rare: one, on one level 4-5 planet in ten; level 5's band burrowers and gliders
- [x] README and manual brought up to date
- [x] The music into bank 1: the NMI switched banks twice a frame (on the AstroCart, two 16K copies with the code read from PSRAM meanwhile; rare crashes in waves). Play now switches no banks
- [x] 144K, not 272K (banks 7-16 were empty): banks 5, 7, 8 free
- [x] Creatures take fright more often with the shuttle low: 75%, climbing to all of them over the band's lowest 16 lines, and there they dodge to and fro (not run off), and often dodge the beam (to 75% at the band's foot); `test_nerve.sh`
- [x] The music and effects in `topscreenroutine`, not `userinterrupt`: the off-screen time is the drawing's, and the music's busy frames lost a frame now and then (the drawing now ends by line 27; ~40 is too late)

## Playtest round (2026-11-30)
- [x] The relic pays 5000
- [x] The Ark lost: about three in four of the hull and hold upgrades kept (`gx_salv`; `test_pod.sh`)
- [x] The guns' sweep on level 3 and 4 planets half as fast again (30 and 45 lines a second; fractional speeds)
- [x] Encounters no harder than wave 6, but wave 7 in sectors 62-64; DEEP RAID at wave 7 (it was given from wave 9, not 10: off by one); saves unaffected

## Quests (2026-12-23; QUESTS.md)
- [x] Every galaxy has a blinker planet (about one in four had none: PAIRS and SURVEY couldn't be earned); saved voyages get one too (`gx_blink`; `test_galaxy.sh`, `test_save.sh`)
- [x] The TALK tab: 11 people, their portraits and words by standing; standing saved with the voyage; `test_talk.sh`
- [x] Paid jobs: specimens and parcels, deadlines, standing with the good and evil pairs; on the sector view, the chart and the BOUNTY tab; `test_jobs.sh`
- [x] First playtest: a new offer each visit, longer for specimens, standing half as fast
- [x] Amends for POOR standing; Lady Zill's thefts and pirates; `test_amends.sh`
- [x] Favours from TRUSTED people, FRIENDS' keepsakes, KEEPSAKES (the 17th achievement); `test_rewards.sh`
- [x] The story: six chapters, two endings, THE ARK (the 18th achievement); the Relic sold only if asked; `test_story.sh`
- [x] The opening: the vault, the stolen Ark, setting out, and Oma Brisk's advice; the voyage starts docked; `test_story.sh`
- [x] The story's five pictures, the user's (`art/story`)
- [ ] What moves in them (`art/story/README.md`)
- [x] The manual: 24 pages, with TALK, people, jobs, standing, the story, the Relic's new rule
- [ ] 2.0: hardware checks and a last playtest (HANDOFF.md), merge `quests` into `main`, tag, publish
- [ ] Play again: the specimens' time, how fast standing moves
- [ ] The TALK screen on hardware: 320C beside 320A, holey DMA off for rows 1-8, the pink creatures' colour change mid-screen
- [ ] The rest: QUESTS.md section 7
- [ ] The manual: the TALK tab, people, standing, jobs (`manualshots.lua` takes a `port_talk` shot already)

## After 1.0
### M7: Full game
- [ ] All tiers, biomes, 24 species, carrier
- [ ] Full soundtrack
- [ ] Ending, rank, high scores
- [ ] Balancing pass
- [ ] The new story ("After the Ark", DESIGN §1) on the title or in an intro
- [ ] Quick Deep Space and Quick Planet Run on the title (practice; nothing saved)
- [x] Our own manual, laid out like the RP6502 port's: story, controls for two buttons, numbered HUD callouts, threats, species, achievements, strategy guide, Captain's Log (2026-11-27; keep it up to date as the game changes)
- [x] Browser build (js7800_astrocart) on GitHub Pages (`.github/workflows/web.yml`)
