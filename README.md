# Cosmic Arc II: Alpha Ro Cluster (Atari 7800)

The sequel to [Cosmic Arc for the RP6502](https://github.com/jasonfrowe/RP6502-Cosmic-Arc),
for the Atari 7800 with the [AstroCart](https://github.com/jasonfrowe/Atari_AstroCart_v4) (MathUnit + second POKEY).

*The Ark was built to save the galaxy. You found a more profitable use for it.*

Chart a 64-sector galaxy of warps, starports and pirates. Defend the Ark in
deep space with its laser and a fighter, beam creatures and ore up from
doomed planets, trade Fuel Ore, Organics and Equipment across 11 starports,
hunt the Relic, and fill the Ark's manifest with a pair of every species.
The people at the ports have work for you, and know things about your ship.

**[▶ Play it in your browser](https://jasonfrowe.github.io/Cosmic_Arc_II_7800/)**
(keyboard or gamepad: the arrows, [Z] and [X]; voyages are kept in the
browser). It runs in [js7800_astrocart](https://github.com/jasonfrowe/js7800_astrocart),
an Atari 7800 emulator with the AstroCart's math unit and second POKEY.

**[The manual](docs/manual/Cosmic_Arc_II_Manual_5x7.pdf)** (a 5 x 7 inch booklet).

![The vault, forced open, and the Ark inside](docs/manual/img/story_vault.png)

![On a planet: the shuttle's beam lifting a creature](docs/manual/img/planet_beam.png)

**Status: 2.0.** New since 1.0: people to talk to at every port, jobs, standing
and favours, a story in six chapters with more than one ending, an opening, two
more achievements, and no more scrambled screens between modes. Voyages saved
in 1.0 still load.

## The game

- **A new galaxy every voyage:** 64 sectors of one-way and two-way warps
  (one-way lanes red on the charts), from Safe Space out to the Outer Rim.
  The sector view, a star chart, a close-up of the warps round the Ark,
  and the achievements.
- **Deep space:** asteroids along eight lanes, raiders, gunships and their
  missiles. The Ark's laser covers the lanes; launch the fighter for the
  pirates, and recall it before the tether runs out.
- **Planets:** six kinds of world at five levels, six kinds of creature,
  ore crates, defence towers whose guns sweep the sky, and a meteor storm
  after the klaxon. Deliver everything before the klaxon and the planet's
  clear: the Ark leaves by itself.
- **Starports:** commodities (makers sell cheap, takers pay, the rim pays
  more), creature bounties, the shipyard (repairs; the hull to 250 energy at
  500 a step; holds to 20 at 1000 a step) and, in Safe Space, the Bank.
- **11 people**, one at each port, on the TALK tab: specimens to bring them and
  parcels to carry, with a last day to do it by. Each has their own opinion of
  you: good standing earns a favour and then a keepsake, poor standing has to be
  mended with a free job, and working for one can put you out of favour with
  another.
- **A story in six chapters**, told by the people at the ports, with more than
  one ending. The voyage goes on after it.
- **The Relic**, hidden on one planet in the galaxy. Think before you sell it.
- **18 achievements**, kept with each voyage.
- **Three saved voyages** on a SaveKey or AtariVox: saved on docking and
  on leaving a port. A new one starts with a short opening (button 2 skips it).
- **Music on two POKEYs.**

## Controls

- **The Ark:** the joystick aims, button 1 fires, button 2 launches the fighter.
- **The fighter:** it flies the way the joystick points, button 1 fires,
  button 2 calls it home.
- **The shuttle (on a planet):** hold down to drop it out of the Ark; the
  joystick flies it; button 1 is the tractor beam (the shuttle stops
  while it's on), button 2 drops what it holds. Dodge the defences' pulse
  (it fires across the screen at the guns' height when they flash). To
  dock, stop under the Ark's doorway and push straight up: it flies itself
  up the tunnel and in. Docked, hold button 2 to leave early.
- **The storm:** when the klaxon sounds, get back aboard: docked, the stick
  fires the Ark's laser up, left or right at the rock coming in. Once it's
  sounded, the rock comes first: the Ark can't leave until it's over.
- **The sector map:** the stick picks a choice (a warp, landing, docking),
  fire goes; button 2 steps through the pages (sector, star chart, close-up,
  achievements). On the star chart the stick moves the cursor and fire
  warps to the sector under it when it's one jump away. A red `>` on a
  warp: there's no way back.
- **A starport:** button 2 changes tab (trade, bounty, shipyard, talk, bank),
  the stick picks a line, fire trades; on bio-bounty, left keeps one for the
  manifest. On talk, fire takes a job or hands it over, left gives it up.
- **The voyage screen** (after the title, with a SaveKey): pick a slot;
  fire continues it or starts a new voyage, button 2 clears it.
- On the title, button 2 opens the hardware check; Select goes straight to a
  planet (for testing).

## Hardware

- Atari 7800 + [AstroCart](https://github.com/jasonfrowe/Atari_AstroCart_v4) (MathUnit at $0420-$043F, POKEYs at $0440 and $0450)
- Two-button joystick (required)
- SaveKey or AtariVox in port 2 for saved voyages (it uses $7400-$79FF);
  without one the game plays, unsaved

## Building

Needs `wasmtime` (for the vendored 7800basic) and Python 3.

```
tools/build.sh     # -> build/cosmicarc.a78
tools/play.sh      # run it in the a7800 fork (SaveKey in port 2)
tools/test_*.sh    # headless tests in the a7800 fork
```

The build also writes `build/test.a78`, the same ROM without the opening, for the
tests. What people say is in `story/people.txt`, and the story in
`story/story.txt`: edit them and build.

The manual: `.venv/bin/python tools/make_manual.py [--shots]` prints the PDF
(`--shots` retakes the screenshots first). It needs Pillow in `.venv`
(`python3 -m venv .venv && .venv/bin/pip install pillow`) and Google Chrome.

- [Design document](docs/DESIGN.md)
- [People, standing and jobs](docs/QUESTS.md)
- [The story](docs/STORY.md) (spoilers!)
- [Roadmap](docs/ROADMAP.md)
- [Engine notes](docs/ENGINE.md): build, cart layout, RAM, pitfalls

## Related projects

- [RP6502-Cosmic-Arc](https://github.com/jasonfrowe/RP6502-Cosmic-Arc): the first game
- [AtariGammaForce](https://github.com/jasonfrowe/AtariGammaForce): banking, scrolling, POKEY music
- [Super_Mega_Pinball_7800](https://github.com/jasonfrowe/Super_Mega_Pinball_7800): dual POKEY, MathUnit
- [Spacewar_7800](https://github.com/jasonfrowe/Spacewar_7800): MathUnit flight model and AI
- [js7800_astrocart](https://github.com/jasonfrowe/js7800_astrocart): browser emulator
