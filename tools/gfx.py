#!/usr/bin/env python3
"""The game's graphics: writes the 160A PNGs in src/gfx/ that 7800basic imports.

Run it after changing the art (needs Pillow: .venv/bin/python tools/gfx.py).
The PNGs are committed, so a normal build doesn't need Pillow.

Art is ASCII: '.' = transparent (color 0), 'a' 'b' 'c' = colors 1, 2, 3 of
the sprite's palette. 160A pixels are about twice as wide as they are
tall, so a round thing is half as wide (in pixels) as it is tall (in lines).
Widths must be multiples of 4 (one byte holds four 160A pixels).

The font: Spacewar 7800's 8x8 menufont (ASCII), glyphs 32-95, one 160A
pixel per font pixel (doublewide characters, 8 pixels a character), in
color 1. Glyphs 91-95 are redrawn as HUD bar segments and a star:
  [ full  \\ three quarters  ] half  ^ a quarter  _ a star
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
GFX = ROOT / "src" / "gfx"

# Index colors only tell 7800basic which of a palette's colors a pixel uses;
# these RGB values are just for looking at the files.
PNG_PALETTE = [0, 0, 0, 200, 60, 60, 120, 30, 30, 255, 170, 170]


def save(name, rows, width=None):
    rows = [r for r in rows]
    w = width or max(len(r) for r in rows)
    assert w % 4 == 0, f"{name}: width {w} not a multiple of 4"
    im = Image.new("P", (w, len(rows)), 0)
    im.putpalette(PNG_PALETTE)
    px = im.load()
    for y, r in enumerate(rows):
        r = r.center(w, ".") if len(r) < w else r
        assert len(r) == w, f"{name} row {y}: {len(r)} != {w}"
        for x, ch in enumerate(r):
            px[x, y] = ".abc".index(ch)
    im.save(GFX / f"{name}.png", bits=2)


def art(text):
    return [ln.strip() for ln in text.strip().splitlines()]


# ---------------------------------------------------------------------------
# The Ark: a saucer, 48 x 32 (two 16-line zones: drawn at y 80, on a zone
# boundary, it costs one object a zone), its hull's middle line on row 15.
# a hull, b stripes and rim, c lights and dome. The bay underneath is where
# the fighter (M2) launches and docks.
ARK = [""] * 6 + [
    "cccccc",
    "cccccccccccc",
    "ccc.cc.cc.cc.ccc",
    "c" * 20,
    "b" * 28,
    "a" * 34,
    "a" * 40,
    "aa" + "b" * 40 + "aa",
    "a" + "aaac" * 11 + "a",
    "a" * 48,
    "aa" + "b" * 44 + "aa",
    "a" * 44,
    "a" * 38,
    "b" * 32,
    "b" * 8 + "." * 12 + "b" * 8,
    "bbbb.cc" + "." * 6 + "cc.bbbb",
    "bb" + "." * 10 + "bb",
]
ARK = [r if r else "." * 48 for r in ARK]
ARK += ["." * 48] * (32 - len(ARK))

# Asteroids: a dark, b body, c highlight.
ROCK_L = art("""
..bbbb..
.bbbbbb.
bbcbbbbb
bccbbbab
bbbbbbab
bbbabbbb
bbbbbbbb
abbbbbab
bbabbbbb
bbbbbcbb
bbbbbccb
abbbbbbb
bbbbabbb
.bbbbbb.
.abbbba.
..bbbb..
""")
ROCK_M = art("""
..bbb...
.bcbbb..
bccbbab.
bbbbbbb.
bbabbbb.
bbbbbab.
abbbbbb.
bbbbcbb.
bbbbbbb.
.bbabbb.
.abbbb..
..bbb...
""")
ROCK_S = art("""
.bb.
bcbb
bbbb
bbab
babb
bbbb
bbbb
.bb.
""")

# Laser bolts, 4 x 4, one per aim direction: 0 up, then clockwise.
BOLTS = [
    art(".c..\n.c..\n.c..\n.c.."),
    art("...c\n..c.\n.c..\nc..."),
    art("....\ncccc\n....\n...."),
    art("c...\n.c..\n..c.\n...c"),
    art(".c..\n.c..\n.c..\n.c.."),
    art("...c\n..c.\n.c..\nc..."),
    art("....\ncccc\n....\n...."),
    art("c...\n.c..\n..c.\n...c"),
]

# The aim marker, 4 x 4
AIM = art(".a..\naaa.\n.a..\n....")

# An explosion, three frames of 8 x 16: c core, b fire, a smoke
BOOM = [
    art("""
........
........
........
........
...cc...
..cccc..
..cbbc..
.ccbbcc.
.ccbbcc.
..cbbc..
..cccc..
...cc...
........
........
........
........
"""),
    art("""
........
...b....
.b....b.
....b...
..bccb..
.bc..cb.
b.c..c.b
.bc..cb.
.bc..cb.
b.c..c.b
.bc..cb.
..bccb..
....b...
.b....b.
...b..b.
........
"""),
    art("""
.a....a.
....a...
a......a
..a..a..
.a....a.
a..a....
......a.
.a...a.a
a.a.....
....a..a
.a......
a...a.a.
..a....a
.a..a...
a.....a.
...a....
"""),
]


# ---------------------------------------------------------------------------
# M2: the fighter, pirates, shots, pods.

# The fighter: the saucer from Cosmic Arc (RP6502)'s lander, 8 x 7 (each
# 160A pixel two of the RP6502's): a dome above and below, the hull, and a
# rim of lights that runs round in four frames. a rim, b hull, c lights.
def saucer_frames():
    frames = []
    for k in range(4):
        rim = ["a"] * 8
        for d in (0, 1):
            rim[(k * 2 + d) % 8] = "c"
        frames.append(["...bb...", ".bbbbbb.", "bbbbbbbb", "".join(rim),
                       "bbbbbbbb", ".bbbbbb.", "...bb..."])
    return frames


# Raider: a small, fast pirate; two frames (its lights blink). b hull, c lights
RAIDER = [art("""
b......b
bb....bb
.bbaabb.
..bccb..
..bccb..
.bbaabb.
bb....bb
b......b
"""), art("""
b......b
bb....bb
.bbccbb.
..baab..
..baab..
.bbccbb.
bb....bb
b......b
""")]

# Gunship: slow, heavy, launches missiles. 12 x 12
GUNSHIP = art("""
....bbbb....
..bbbbbbbb..
.bbaabbaabb.
bbbbbbbbbbbb
bbccbbbbccbb
bbbbbbbbbbbb
.bbaaaaaabb.
..bbbbbbbb..
...b.bb.b...
..b..bb..b..
.b...bb...b.
............
""")

# Missile: 4 x 4, two frames
MISSILE = [art(".c..\ncac.\n.c..\n...."), art(".a..\naca.\n.a..\n....")]

# A shot (fighter, turret, pirate: the palette tells them apart), 4 x 4
DOT = art("....\n.cc.\n.cc.\n....")

# Salvage pod: 4 x 8, two frames
POD = [art(".bb.\nbaab\nbccb\nbccb\nbccb\nbccb\nbaab\n.bb."),
       art(".bb.\nbaab\nbaab\nbaab\nbaab\nbaab\nbaab\n.bb.")]


# ---------------------------------------------------------------------------
# M3: the planet.

RP6502 = Path.home() / "Software" / "rp6502" / "RP6502-Cosmic-Arc" / "Sprites"

# Creatures: Cosmic Arc (RP6502)'s beasties: 5 kinds, each 2 frames facing
# right then 2 facing left, 8 x 8; one 160A pixel per RP6502 pixel. A sixth
# kind is the first again. Each kind takes one colour of the creatures'
# palette (P2): a, b, c, a, b, c.
CREATURE_ART = [0, 1, 2, 3, 4, 0]
CREATURE_INK = "abcabc"


def creature_frames():
    src = Image.open(RP6502 / "beasties.png").convert("RGBA")
    sp = src.load()
    out = []
    for kind, art_k in enumerate(CREATURE_ART):
        for f in range(4):
            x0 = (art_k * 4 + f) * 8
            out.append(["".join(CREATURE_INK[kind] if sp[x0 + x, y][3] else "." for x in range(8))
                        for y in range(8)])
    return out


# The tractor beam: 8 x 16 segments (one plotsprite a zone), stacked
# shuttle to ground. Solid (every line the same, so overlapping pieces don't
# show); it shimmers by palette: the BASIC cycles P3's colours, as the
# RP6502 game cycles its beam's palette.
BEAM = [["..bccb.."] * 16, ["..bccb.."] * 16]

# An ore crate, 8 x 8. a band, b box, c ore glints
CRATE = art("""
bbbbbbbb
baaaaaab
bcbbcbbb
bbbcbbcb
bcbbbbbb
bbbbcbbb
baaaaaab
bbbbbbbb
""")

# A defence tower segment (8 x 16, stacked), and the turret that rides it
TOWER = art("""
..aaaa..
..a..a..
..aaaa..
...aa...
..a..a..
..aaaa..
..a..a..
..aaaa..
...aa...
..a..a..
..aaaa..
..a..a..
..aaaa..
...aa...
..a..a..
..aaaa..
""")
TURRET = art("""
...cc...
...cc...
..bccb..
.bbbbbb.
bbabbabb
bbbbbbbb
.bb..bb.
.b....b.
""")

# The Ark's tunnel (under it, down to the shuttle's ceiling: where to dock,
# as in the RP6502 game), 8 x 16, drawn twice: rails, a ring every 4 lines.
# In the Ark's palette: a hull, c lights.
TUNNEL = [("acccccca" if y % 4 == 0 else ".a....a.") for y in range(16)]


# The defences' pulse: right across the screen, 80 x 4, drawn twice
PULSE = ["b" * 80, "c" * 80, "c" * 80, "b" * 80]


# (unused now: the stun pulse is gone)
def ring():
    rows = []
    for y in range(16):
        r = ""
        for x in range(16):
            d = ((x - 7.5) ** 2 / 64 + (y - 7.5) ** 2 / 56) ** 0.5
            r += "c" if 0.82 < d < 1.0 else "."
        rows.append(r)
    return rows


# Terrain: characters after the font (codes 128 on, (64 + n) * 2). The
# ground is one row of these (zone 10): grass along the top, soil under it,
# the surface at the row's top line (y 160). One row only: a row of 21
# doublewide characters costs MARIA about 200 cycles a line, and the zone
# above (where the creatures stand) must keep its time for sprites.
# a grass, b soil, c stones.
# The surface rises and falls within the row: three levels, its top line 0,
# 4 or 8 lines down (FLAT0/4/8), and slopes a level up or down across a
# character (DOWN0: from 0 to 4 ...). tools/planet.py lays them out and
# writes each column's depth and slope for the game (creatures walk on it).
SOIL = ["bbbbbbbb", "bbcbbbbb", "bbbbbbbb", "bbbbbcbb", "bbbbbbbb", "bcbbbbbb", "bbbbbbbb",
        "bbbbbbcb", "bbbbbbbb", "bbbcbbbb", "bbbbbbbb", "cbbbbbbb", "bbbbbbbb", "bbbbbcbb",
        "bbbbbbbb", "bbcbbbbb"]
T_FLAT0, T_FLAT4, T_FLAT8, T_DOWN0, T_DOWN4, T_UP4, T_UP8, T_ROCK0 = range(64, 72)


def ground_tile(depth_at):
    """depth_at(x) -> the surface's line at pixel x (0-7)."""
    rows = []
    for y in range(16):
        r = ""
        for x in range(8):
            d = depth_at(x)
            if y < d:
                r += "."
            elif y == d:
                r += "a"
            elif y == d + 1:
                r += "a" if (x + y) % 3 else "b"
            else:
                r += SOIL[y][x]
        rows.append(r)
    return rows


TILES = {
    T_FLAT0: ground_tile(lambda x: 0),
    T_FLAT4: ground_tile(lambda x: 4),
    T_FLAT8: ground_tile(lambda x: 8),
    T_DOWN0: ground_tile(lambda x: x // 2),         # 0 -> 4 going right
    T_DOWN4: ground_tile(lambda x: 4 + x // 2),     # 4 -> 8
    T_UP4: ground_tile(lambda x: 4 - x // 2),       # 4 -> 0
    T_UP8: ground_tile(lambda x: 8 - x // 2),       # 8 -> 4
}
r0 = ground_tile(lambda x: 0)                         # flat, a stone on top
r0[0] = "..cc...."
TILES[T_ROCK0] = ["..c....."] + r0[1:]
TILES[T_ROCK0][0] = "..cc...."


# More glyphs after the terrain (index n: character code 2n; the codes are
# in src/asm/common.asm, CH_*). '.' clear, a b c: colors 1-3 of the palette
# they're drawn in (stars P5; the planet's HUD P0: white, yellow, red; the
# energy icon P7). Up to 16 lines (a zone); text sits in the top 8.
def _pad(rows, top=0):
    rows = ["........"] * top + rows
    return rows + ["........"] * (16 - len(rows))


TRACK = "a.a.a.a."                      # the scanner's track (line 9)


def _scan(marks):
    rows = _pad(marks, 3)
    rows[9] = "".join(m if m != "." else t for m, t in zip(rows[9], TRACK))
    return rows


_BEAST_FULL = ["..bbbb..", ".bbbbbb.", "bb.bb.bb", "bbbbbbbb", ".bbbbbb.", "..b..b..", ".b....b."]
_BEAST_LOOSE = ["..aaaa..", ".a....a.", "a.a..a.a", "a......a", ".a....a.", "..a..a..", ".a....a."]
EXTRA = {
    72: _pad(["........", "........", "........", "...b...."]),            # a star (color 2)
    73: _pad(["........", "........", "...c....", "..ccc...", "...c...."]),  # a bright star (3)
    74: _scan([]),                                                         # scanner: track
    75: _scan(["a......."] * 9),                                           # ... its left end
    76: _scan([".......a"] * 9),                                           # ... its right end
    77: _scan(["", "", "", "...a....", "...a....", "..aaa..."]),            # ... a tower
    78: _scan(["", "..aaaa..", "aaaaaaaa", "..a..a.."]),                   # ... the Ark
    79: _scan(["", "", "", "..bb....", ".bbbb...", ".b..b..."]),            # ... a creature
    80: _scan(["", "", "...aa...", ".aaaaaa.", "..a..a.."]),                # ... the shuttle
    81: _scan(["", "..cc....", ".cccc...", ".cccc...", "..cc...."]),        # ... the storm's rock
    82: _pad(_BEAST_LOOSE),                                                # HUD: a creature loose
    83: _pad(_BEAST_FULL),                                                 # ... caught
    84: _pad(["....aa..", "...aa...", "..aa....", ".aaaaa..", "...aa...", "..aa....", ".aa....."]),  # energy (P7)
    85: _pad(["aa......"] + ["a......."] * 5 + ["aa......"]),              # the bay: [
    86: _pad(["......aa"] + [".......a"] * 5 + ["......aa"]),              # ... ]
    87: _pad(["aaaaaaa.", "acacaca.", "aacacaa.", "acacaca.", "aacacaa.", "aaaaaaa."], 1),  # ... ore
    88: _pad(["", "", "...aa...", ".aaaaaa.", "aaaaaaaa", "..a..a.."]),   # the shuttle
    89: _pad(["c.....c.", ".c...c..", "..c.c...", "...c....", "..c.c...", ".c...c..", "c.....c."]),  # ... lost
}
for _k, _v in EXTRA.items():
    EXTRA[_k] = [(r or "........") for r in _v]


def font():
    src = Image.open(GFX / "menufont.png")
    sp = src.load()
    first, last = 32, 95
    n = max(max(TILES), max(EXTRA)) + 1
    # 16 lines a glyph (a 16-line zone), the letter in the top 8
    im = Image.new("P", (n * 8, 16), 0)
    im.putpalette(PNG_PALETTE)
    px = im.load()
    for i in range(64):
        for y in range(8):
            for x in range(8):
                px[i * 8 + x, y] = 1 if sp[(first + i) * 8 + x, y] else 0
    for code, rows in list(TILES.items()) + list(EXTRA.items()):
        assert len(rows) == 16 and all(len(r) == 8 for r in rows), code
        for y in range(16):
            for x in range(8):
                px[code * 8 + x, y] = ".abc".index(rows[y][x])
    # HUD bar segments (7 lines high, a gap below) and a star
    special = {
        91: ["aaaaaaa."] * 6,          # [ full
        92: ["aaaaa..."] * 6,          # \ three quarters
        93: ["aaa....."] * 6,          # ] half
        94: ["a......."] * 6,          # ^ a quarter
        95: ["........", "........", "........", "...a....",
             "........", "........"],  # _ a star
    }
    for code, rows in special.items():
        i = code - first
        rows = ["........"] + rows + ["........"] * (7 - len(rows))
        for y in range(8):
            for x in range(8):
                px[i * 8 + x, y] = 1 if rows[y][x] == "a" else 0
    im.save(GFX / "font.png", bits=2)


# ---------------------------------------------------------------------------
# The 40-column font (320A, one byte a glyph line, 8 hi-res pixels: the map
# and port screens, sector.asm). Glyph n at byte 2n (codes as the 160A
# font's: (ASCII - 32) * 2), so the game's text routines work on it too.
# Page p holds glyph line 15 - p (MARIA counts a zone's lines down). Written
# as assembly (src/asm/font320.asm, page-aligned in the map's bank).
# After the text (codes 0-126): the star chart's tiles (codes 128 on, see
# ch_* in sector.asm). The chart puts a node every 3 characters, 2 link
# characters (A, B) between: a node 128 + 4 symbol + 2 down (its symbol in
# lines 0-6, centred at x 3.5, line 3; its link down in lines 7-15); link A
# 160 + 2k, link B CH_LINKB[k] (k: 1 across, 2 down-right, 4 down-left), so
# A's combine by OR and B follows A. The diagonals run from one node's centre
# to the next row's, 24 pixels across and 16 lines down, over A and B.
NODE_SYMS = [
    ["..####..", ".##..##.", ".....##.", "....##..", "...##...", "........", "...##..."],   # ? unknown
    ["........", "..####..", ".##..##.", ".##..##.", ".##..##.", "..####..", "........"],   # empty: a ring
    ["########", "##....##", "##.##.##", "##.##.##", "##.##.##", "##....##", "########"],   # port
    ["..####..", ".######.", "########", "########", "########", ".######.", "..####.."],   # planet
    ["#.#.#.#.", ".#.#.#.#", "#.#.#.#.", ".#.#.#.#", "#.#.#.#.", ".#.#.#.#", "#.#.#.#."],   # nebula
]
CH_LINKB = [None, 148, 150, 152, 154, 156, 158, 246]    # (sector.asm's ch_linkb)


def chart_link(k, part):
    """Link character A (part 0, pixels 8-15 after the node) or B (1, 16-23)."""
    g = [["."] * 8 for _ in range(16)]
    if k & 1:
        g[3] = ["#"] * 8
    for y in range(5, 16):
        for bit, x in ((2, 3.5 + 1.5 * (y - 3)), (4, 27.5 - 1.5 * (y - 3))):
            if k & bit:
                for px in (int(x - 0.5), int(x - 0.5) + 1):
                    lx = px - 8 - 8 * part
                    if 0 <= lx < 8:
                        g[y][lx] = "#"
    return ["".join(r) for r in g]


def chart_tiles():
    t = {}
    for sym, rows in enumerate(NODE_SYMS):
        for down in (0, 1):
            g = rows + ["........"] * 9
            if down:
                for y in range(7, 16):
                    g[y] = "...##..."
            t[64 + sym * 2 + down] = g
    for k in range(8):
        t[80 + k] = chart_link(k, 0)
        if k:
            t[CH_LINKB[k] // 2] = chart_link(k, 1)
    # 88: the Ark's node, blinking: a solid block over its symbol
    t[88] = ["########"] * 7 + ["........"] * 9
    # 124, 125 (codes 248, 250): a node drawn on top in colour (a port, a
    # planet, a nebula, the Ark's): no symbol in the grey text, just the link down
    t[124] = ["........"] * 16
    t[125] = ["........"] * 7 + ["...##..."] * 9
    return t

# Achievement icons (the achievements screen, bank 6): 16 x 16 in the
# 40-column font, two glyphs each (90 + 2i left, 91 + 2i right: codes
# 180 + 4i, 182 + 4i). Grey until earned, then in colour.
ICONS = [
    # 0 PAIRS: two creatures, side by side
    ["................",
     "................",
     "..###......###..",
     ".#####....#####.",
     ".##.##....##.##.",
     ".#####....#####.",
     "..###......###..",
     ".#####....#####.",
     "#.###.#..#.###.#",
     "..###......###..",
     ".##.##....##.##.",
     ".#...#....#...#.",
     "##...##..##...##",
     "................",
     "................",
     "................"],
    # 1 SURVEY: a lens
    ["................",
     "....######......",
     "..##......##....",
     ".#..........#...",
     ".#..##......#...",
     "#..#........#...",
     "#..#.........#..",
     "#............#..",
     ".#..........#...",
     ".#..........#...",
     "..##......###...",
     "....######.###..",
     "............###.",
     ".............###",
     "..............#.",
     "................"],
    # 2 ACE: crosshairs
    ["................",
     ".......##.......",
     ".......##.......",
     "....########....",
     "...##..##..##...",
     "..##...##...##..",
     "..#..........#..",
     "####...##...####",
     "####...##...####",
     "..#..........#..",
     "..##...##...##..",
     "...##..##..##...",
     "....########....",
     ".......##.......",
     ".......##.......",
     "................"],
    # 3 CHARTED: linked nodes
    ["................",
     ".##.....##....##",
     ".##.....##....##",
     "..#....#..#..#..",
     "...#..#....##...",
     "....##.....##...",
     "....##....#..#..",
     "...#..#..#....#.",
     "..#....##......#",
     ".##....##.....##",
     ".##...#..#....##",
     "..#..#....#..#..",
     "...##......##...",
     "...##......##...",
     "................",
     "................"],
    # 4 TYCOON: stacked coins
    ["................",
     ".....######.....",
     "...##......##...",
     "...##########...",
     "...##......##...",
     "...##########...",
     ".######.##......",
     "#......##.##....",
     "##########......",
     "#......#..##....",
     "##########.##...",
     "#......#..###...",
     "##########......",
     "................",
     "................",
     "................"],
    # 5 REFIT: a spanner
    ["................",
     "..........##....",
     ".........##..##.",
     ".........##.##..",
     ".........#####..",
     "........######..",
     ".......####.....",
     "......####......",
     ".....####.......",
     "....####........",
     "..#####.........",
     ".##.###.........",
     "##..##..........",
     ".####...........",
     "................",
     "................"],
    # 6 RELIC: a crystal
    ["................",
     "......####......",
     ".....#.##.#.....",
     "....#..##..#....",
     "...##########...",
     "..#...#..#...#..",
     ".#....#..#....#.",
     "################",
     ".#....#..#....#.",
     "..#...#..#...#..",
     "...#...##...#...",
     "....#..##..#....",
     ".....#.##.#.....",
     "......####......",
     ".......##.......",
     "................"],
    # 7 UNTOUCHED: a shield
    ["................",
     "..############..",
     ".#............#.",
     ".#.##########.#.",
     ".#.##########.#.",
     ".#.##########.#.",
     ".#.##########.#.",
     ".#..########..#.",
     "..#.########.#..",
     "..#..######..#..",
     "...#..####..#...",
     "....#..##..#....",
     ".....#....#.....",
     "......####......",
     "................",
     "................"],
    # 8 CLEAN SWEEP: the beam lifting a creature
    ["................",
     "....########....",
     "..############..",
     "....#......#....",
     "...#........#...",
     "...#..####..#...",
     "..#..##..##..#..",
     "..#..######..#..",
     ".#....####....#.",
     ".#...##..##...#.",
     "#....#....#....#",
     "#..............#",
     "################",
     "................",
     "................",
     "................"],
    # 9 STORM CHASER: a rock, burst
    ["................",
     "#.......#......#",
     ".#......#.....#.",
     "..#...#####..#..",
     "....##.##.##....",
     "...##.##.###....",
     "#..#########...#",
     ".####.###.###.#.",
     "...####.#####...",
     "...##.####.##...",
     "....#######.....",
     "..#...###....#..",
     ".#.....#......#.",
     "#......#.......#",
     "................",
     "................"],
    # 10 FAR SHORE: a flag on a star
    ["................",
     "....#######.....",
     "....########....",
     "....#######.....",
     "....#...........",
     "....#...........",
     "....#...........",
     "....#....#......",
     "...###...#......",
     "..#####.###.....",
     "##################",
     "..#####.###.....",
     "...###...#......",
     "....#....#......",
     "................",
     "................"],
    # 11 DEEP RAID: X, wave ten
    ["................",
     "#####....######.",
     ".##.....##....##",
     ".##.....##...###",
     ".##.....##..####",
     ".##.....##.##.##",
     ".##.....####..##",
     ".##.....###...##",
     ".##.....##....##",
     "####.....######.",
     "................",
     "#..#..#..#..#..#",
     ".##..##..##..##.",
     "#..#..#..#..#..#",
     "................",
     "................"],
    # 12 MERCHANT: a pair of scales
    ["................",
     ".......##.......",
     ".......##.......",
     "################",
     ".#.....##.....#.",
     ".#.....##.....#.",
     "#.#....##....#.#",
     "#.#....##....#.#",
     "#..#...##...#..#",
     "#####..##..#####",
     ".###...##...###.",
     ".......##.......",
     ".......##.......",
     ".....######.....",
     "....########....",
     "................"],
    # 13 BANKER: a vault
    ["................",
     "################",
     "#..............#",
     "#.############.#",
     "#.#..........#.#",
     "#.#...####...#.#",
     "#.#..#.##.#..###",
     "#.#..######..#.#",
     "#.#..#.##.#..###",
     "#.#...####...#.#",
     "#.#..........#.#",
     "#.############.#",
     "#..............#",
     "################",
     ".##..........##.",
     "................"],
    # 14 LOADED: crates
    ["................",
     "................",
     "....########....",
     "....#.#..#.#....",
     "....#..##..#....",
     "....#.#..#.#....",
     "....########....",
     "########.#######",
     "#.#..#.#.#.#..#.",
     "#..##..#.#..##.#",
     "#.#..#.#.#.#..#.",
     "########.#######",
     "................",
     "................",
     "................",
     "................"],
    # 15 LIFEBOAT: the pod (the saucer)
    ["................",
     "................",
     "................",
     "......####......",
     ".....######.....",
     "...##########...",
     ".##############.",
     "#.#.#.#.#.#.#.#.",
     ".##############.",
     "...##########...",
     ".....#....#.....",
     "....#......#....",
     "................",
     "................",
     "................",
     "................"],
]


# ... and a 17th, KEEPSAKES: a parcel tied with a bow. In bank 6's copy of the
# font only, over the star chart's tiles (codes 168, 170), and an 18th, THE ARK,
# with its lamp (172, 174).
ICON_ARK = [
    "......####......",
    ".....######.....",
    ".....######.....",
    "......####......",
    ".......##.......",
    "......####......",
    "....########....",
    "..############..",
    ".##############.",
    "################",
    ".##############.",
    "..############..",
    "....##....##....",
    "................",
    "................",
    "................",
]
ICON_KEEP = [
    "................",
    "....###..###....",
    "...#...##...#...",
    "...#...##...#...",
    "....###..###....",
    "..############..",
    "..#....##....#..",
    "..############..",
    "...#...##...#...",
    "...#...##...#...",
    "...#...##...#...",
    "...#...##...#...",
    "...##########...",
    "................",
    "................",
    "................",
]


def icon_glyphs():
    t = {}
    for i, rows in enumerate(ICONS):
        rows = [(r + "." * 16)[:16] for r in rows]
        t[90 + 2 * i] = [r[:8] for r in rows]
        t[91 + 2 * i] = [r[8:] for r in rows]
    return t


# The close-up chart's circuit tiles (achieve.asm), at odd codes (the text's
# glyphs are at even ones: a 320A character is one byte, any code works).
# Each sector is a box 4 characters wide: its kind's end, two digits, a
# closing end; the Ark's inverted. Links fill whole cells so they meet the
# boxes' edges: across (the middle lines), down (between the digits),
# diagonals corner to corner, and X where two cross.
CZ_DIG, CZ_DIGI = 129, 149       # + 2 x digit
CZ_LEFT, CZ_LEFTI = 169, 179     # + 2 x kind (0 empty, port, planet, nebula, 4 unknown)
CZ_RIGHT, CZ_RIGHTI = 189, 191
CZ_ACROSS, CZ_DOWNL, CZ_DOWNR, CZ_DIAGR, CZ_DIAGL, CZ_X = 193, 195, 197, 199, 201, 203
CZ_KINDS = [
    ["....", "....", ".##.", ".##.", "....", "...."],      # empty
    ["####", "#..#", "#..#", "#..#", "#..#", "####"],      # port
    [".##.", "####", "####", "####", "####", ".##."],      # planet
    ["#...", ".#.#", "..#.", "#...", ".#.#", "..#."],      # nebula
    [".##.", "#..#", "..#.", ".#..", "....", ".#.."],      # unknown
]


def cz_glyphs():
    src = Image.open(GFX / "menufont.png")
    sp = src.load()

    def frame():
        return [list("########"), list("########")] + [list("........") for _ in range(12)] + \
               [list("########"), list("########")]

    def inv(g):
        return ["".join("." if c == "#" else "#" for c in r) for r in g]

    t = {}
    for d in range(10):
        g = frame()
        for y in range(8):
            for x in range(8):
                if sp[(48 + d) * 8 + x, y]:
                    g[4 + y][x] = "#"
        g = ["".join(r) for r in g]
        t[CZ_DIG + 2 * d] = g
        t[CZ_DIGI + 2 * d] = inv(g)
    for k, icon in enumerate(CZ_KINDS):
        g = frame()
        for y in range(16):
            g[y][0] = g[y][1] = "#"
        for y, row in enumerate(icon):
            for x, c in enumerate(row):
                if c == "#":
                    g[5 + y][3 + x] = "#"
        g = ["".join(r) for r in g]
        t[CZ_LEFT + 2 * k] = g
        t[CZ_LEFTI + 2 * k] = inv(g)
    g = frame()
    for y in range(16):
        g[y][6] = g[y][7] = "#"
    g = ["".join(r) for r in g]
    t[CZ_RIGHT] = g
    t[CZ_RIGHTI] = inv(g)
    t[CZ_ACROSS] = ["........"] * 7 + ["########"] * 2 + ["........"] * 7
    t[CZ_DOWNL] = [".......#"] * 16
    t[CZ_DOWNR] = ["#......."] * 16
    dr = ["".join("#" if x in (y // 2, y // 2 + 1) else "." for x in range(8)) for y in range(16)]
    dl = ["".join("#" if x in (7 - y // 2, 6 - y // 2) else "." for x in range(8)) for y in range(16)]
    t[CZ_DIAGR] = dr
    t[CZ_DIAGL] = dl
    t[CZ_X] = ["".join("#" if a == "#" or b == "#" else "." for a, b in zip(r1, r2)) for r1, r2 in zip(dr, dl)]
    return t


def font320():
    src = Image.open(GFX / "menufont.png")
    sp = src.load()
    glyphs = {}
    for i in range(64):
        rows = []
        for y in range(8):
            rows.append("".join("#" if sp[(32 + i) * 8 + x, y] else "." for x in range(8)))
        glyphs[i] = rows + ["........"] * 8
    glyphs.update(chart_tiles())
    glyphs.update(icon_glyphs())
    # 122 (code 244): the star chart's cursor, corner brackets round a node
    glyphs[122] = ["###..###", "#......#", "#......#", "........", "........", "#......#",
                   "#......#", "###..###"] + ["........"] * 8
    odd = cz_glyphs()
    # the text's inverse (code + 1: odd codes 1-127): a bar over lines 0-7
    # with the letter cut out, for the tab bars and the selected line
    for i in range(64):
        odd[2 * i + 1] = ["".join("." if c == "#" else "#" for c in r) for r in glyphs[i][:8]] + \
            ["........"] * 8
    n = 128
    out = ["; Generated by tools/gfx.py (font320). Do not edit.",
           "; The 40-column font: page p holds glyph line 15 - p; glyph n at byte 2n.",
           "; (Its label is in cosmicarc.bas: banks 4 and 6 each have a copy at $A000.)"]
    for p in range(16):
        line = 15 - p
        b = []
        for code in range(2 * n):
            g = glyphs.get(code // 2) if code % 2 == 0 else odd.get(code)
            v = 0
            if g:
                for x, ch in enumerate(g[line]):
                    if ch == "#":
                        v |= 0x80 >> x
            b.append(v)
        b += [0] * (256 - len(b))
        for k in range(0, 256, 32):
            out.append("    .byte " + ",".join(str(v) for v in b[k:k + 32]))
    (ROOT / "src" / "asm" / "font320.asm").write_text("\n".join(out) + "\n")
    # bank 6's copy (7800basic won't inline one file twice)
    for p in range(16):
        at = 3 + p * 8 + 168 // 32
        b = out[at].split(None, 1)[1].split(",")
        for r, c in ((ICON_KEEP[15 - p], 168), (ICON_ARK[15 - p], 172)):
            b[c % 32], b[c % 32 + 2] = (str(int(h.replace("#", "1").replace(".", "0"), 2)) for h in (r[:8], r[8:]))
        out[at] = "    .byte " + ",".join(b)
    (ROOT / "src" / "asm" / "font320b.asm").write_text("\n".join(out) + "\n")


def main():
    GFX.mkdir(parents=True, exist_ok=True)
    save("ark", ARK, 48)
    save("rock_l", ROCK_L)
    save("rock_m", ROCK_M)
    save("rock_s", ROCK_S)
    for i, b in enumerate(BOLTS):
        save(f"bolt{i}", b)
    save("aim", AIM)
    for i, b in enumerate(BOOM):
        save(f"boom{i}", b)
    for i, fr in enumerate(saucer_frames()):
        save(f"saucer{i}", fr)
    for i, fr in enumerate(RAIDER):
        save(f"raider{i}", fr)
    save("gunship", GUNSHIP)
    for i, fr in enumerate(MISSILE):
        save(f"missile{i}", fr)
    save("dot", DOT)
    for i, fr in enumerate(POD):
        save(f"pod{i}", fr)
    for i, fr in enumerate(creature_frames()):
        save(f"creature{i:02d}", fr)
    for i, fr in enumerate(BEAM):
        save(f"beam{i}", fr)
    save("crate", CRATE)
    save("tower", TOWER)
    save("turret", TURRET)
    save("tunnel", TUNNEL)
    save("pulse", PULSE)
    font()
    font320()
    print("gfx: wrote", ", ".join(sorted(p.stem for p in GFX.glob("*.png"))))


if __name__ == "__main__":
    main()
