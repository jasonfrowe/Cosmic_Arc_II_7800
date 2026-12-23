#!/usr/bin/env python3
"""The story's pictures, for bank 5 (scene.asm).

    tools/scenes.py                 art/story/NAME.png -> src/gen/scenetab.asm,
                                    scenecol.asm, scenes.asm (tools/build.sh runs it)
    tools/scenes.py --placeholders  draw a stand-in for each PNG that's missing
    tools/scenes.py --preview DIR   each as the 7800 shows it, 4 x 2 times the size

A picture is 160 x 96 (or 320 x 96, its pixels doubled across: halved here),
160A, in cells of 8 x 16: at most 3 colours a cell besides the picture's one
background, and at most 6 palettes of 3 for them all (art/story/README.md). A
cell that breaks the rules is brought into line, and said so.

Each picture is a 4K graphics block (its six rows of 40 bytes side by side in
each page, page p holding line 15 - p) at $9000, $A000, $B000. A row is drawn
as runs of cells that share a palette. The font, the capitals' 8 lines, is in
the first 2K, codes 4-67; the runs' tables after it in the same pages.

Standard library only: the build needs no Pillow.
"""
import random
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import faces  # noqa: E402

SCENES = ["lamp", "basket", "drawing_room"]
ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "art" / "story"
W, H, CW, CH, COLS, ROWS, NPAL = 160, 96, 8, 16, 20, 6, 6


F = vars(faces)     # (its PNG reader, writer and colours)
PAL = F["palette"]()


def load(name):
    rows = F["read_png"](ART / f"{name}.png")
    if len(rows) == H and len(rows[0]) == 2 * W:
        rows = [r[::2] for r in rows]
    if len(rows) != H or len(rows[0]) != W:
        sys.exit(f"{name}.png: {len(rows[0])} x {len(rows)}, should be {W} x {H}")
    exact = {v: k for k, v in sorted(PAL.items(), reverse=True)}
    near = {}

    def snap(c):
        if c not in near:
            near[c] = exact[c] if c in exact else 0 if max(c) < 24 else F["nearest"](c, PAL)
        return near[c]
    return [[snap(c) for c in r] for r in rows]


def dist(a, b):
    return sum((x - y) ** 2 for x, y in zip(F["oklab"](PAL[a]), F["oklab"](PAL[b])))


def group(sets):
    """palettes of 3 that hold every set, at most NPAL if one of many orders finds it"""
    sets = [s for s in set(sets) if s and not any(s < t for t in sets)]
    best, rnd = None, random.Random(1)
    for go in range(400):
        order = sorted(sets, key=lambda s: (-len(s), sorted(s)))
        if go:
            rnd.shuffle(order)
        pals = []
        for s in order:
            fits = [p for p in pals if len(p | s) <= 3]
            if fits:
                max(fits, key=lambda p: len(p & s)).update(s)
            else:
                pals.append(set(s))
        if best is None or len(pals) < len(best):
            best = pals
        if len(best) <= NPAL:
            break
    return best


def fit(name, px):
    """(background, 6 palettes, each cell's palette, the pixels as they'll show)"""
    bg = Counter(c for r in px for c in r).most_common(1)[0][0]
    cells, said = {}, []
    for cy in range(ROWS):
        for cx in range(COLS):
            n = Counter(px[y][x] for y in range(cy * CH, cy * CH + CH) for x in range(cx * CW, cx * CW + CW))
            n.pop(bg, None)
            if len(n) > 3:
                said.append(f"column {cx + 1}, row {cy + 1}: {len(n)} colours")
            cells[cy, cx] = Counter(dict(n.most_common(3)))
    pals = group([frozenset(n) for n in cells.values()])
    if len(pals) > NPAL:
        said.append(f"{len(pals)} groups of 3 needed, {NPAL} to be had: the least used went")
        use = Counter()
        for n in cells.values():
            if n:
                use[next(i for i, p in enumerate(pals) if set(n) <= p)] += sum(n.values())
        pals = [pals[i] for i, _ in use.most_common(NPAL)]
    pals = [sorted(p) for p in pals] + [[]] * (NPAL - len(pals))
    which, out = {}, [r[:] for r in px]
    for (cy, cx), n in cells.items():
        def cost(p):
            return sum(k * min(dist(c, q) for q in [*p, bg]) for c, k in n.items())
        k = which[cy, cx] = min(range(NPAL), key=lambda i: cost(pals[i])) if n else None
        allow = [bg] + (pals[k] if n else [])
        for y in range(cy * CH, cy * CH + CH):
            for x in range(cx * CW, cx * CW + CW):
                if out[y][x] not in allow:
                    out[y][x] = min(allow, key=lambda q: dist(q, px[y][x]))
    print(f"{name}.png: background ${bg:02X}, {sum(1 for p in pals if p)} groups" + "".join(f"\n  changed: {s}" for s in said))
    return bg, pals, which, out


def build():
    # the font: page p (0-7) holds glyph line 7 - p, code c the character 28 + c
    font = [int(v) for ln in (ROOT / "src" / "asm" / "font320.asm").read_text().splitlines()
            if ln.strip().startswith(".byte") for v in ln.split(None, 1)[1].split(",")]
    low = bytearray(0x800)
    for p in range(8):
        for c in range(64):
            low[p * 256 + 4 + c] = font[(p + 8) * 256 + 2 * c]
    free = [[p * 256 + 68, p * 256 + 256] for p in range(8)]       # (after it, in each page)
    mem = bytearray(0x3000)
    tab = ["; Generated by tools/scenes.py from art/story. Do not edit.",
           "; $8003-$87FF: the font (codes 4-67, 8 pages), and the pictures' runs: for each",
           "; row, (palette << 5) | (32 - bytes) and the first cell, to an $FF"]
    at, bgs, cols = [], [], []
    for n, name in enumerate(SCENES):
        bg, pals, which, px = fit(name, load(name))
        bgs.append(bg)
        cols += [c for p in pals for c in (p + [0, 0, 0])[:3]]
        for cy in range(ROWS):
            runs, cx = [], 0
            while cx < COLS:
                k, x0 = which[cy, cx], cx
                while cx < COLS and which[cy, cx] == k and cx - x0 < 16:
                    cx += 1
                if k is not None:
                    runs += [(k << 5) | ((32 - 2 * (cx - x0)) & 31), x0]
            runs.append(0xFF)
            room = next((f for f in free if f[1] - f[0] >= len(runs)), None)
            if not room:
                sys.exit("scenes: no room for the pictures' runs")
            low[room[0]:room[0] + len(runs)] = bytes(runs)
            at.append(0x8000 + room[0])
            room[0] += len(runs)
            for cx in range(COLS):
                pal = pals[which[cy, cx]] if which[cy, cx] is not None else []
                for ln in range(CH):
                    r = px[cy * CH + ln][cx * CW:cx * CW + CW]
                    v = [0 if c == bg else pal.index(c) + 1 for c in r]
                    o = n * 0x1000 + (15 - ln) * 256 + cy * 40 + cx * 2
                    mem[o] = v[0] << 6 | v[1] << 4 | v[2] << 2 | v[3]
                    mem[o + 1] = v[4] << 6 | v[5] << 4 | v[6] << 2 | v[7]
    # ($FF ends a row: no run looks like it, a palette is 0-5)
    tab += ["    .byte " + ",".join(str(v) for v in low[k:min(k + 32, 0x800)]) for k in range(3, 0x800, 32)]
    col = ["; Generated by tools/scenes.py from art/story. Do not edit.",
           "sc_rlo .byte " + ",".join(str(a & 255) for a in at), "sc_rhi .byte " + ",".join(str(a >> 8) for a in at),
            "sc_bg .byte " + ",".join(f"${c:02X}" for c in bgs), "sc_cols"]
    col += ["    .byte " + ",".join(f"${c:02X}" for c in cols[k:k + 18]) for k in range(0, len(cols), 18)]
    gen = ROOT / "src" / "gen"
    gen.mkdir(parents=True, exist_ok=True)
    (gen / "scenetab.asm").write_text("\n".join(tab) + "\n")
    (gen / "scenecol.asm").write_text("\n".join(col) + "\n")
    end = len(mem) - 4                                              # (the bank's last bytes: 7800basic's)
    (gen / "scenes.asm").write_text("; Generated by tools/scenes.py from art/story. Do not edit.\n; the pictures, $9000-$BFFF (bank 5)\n"
                                    + "".join("    .byte " + ",".join(str(v) for v in mem[k:min(k + 32, end)]) + "\n" for k in range(0, end, 32)))


# ---- stand-ins until the art is ready ----
def placeholder(name):
    g = [[0] * W for _ in range(H)]

    def oval(cx, cy, rx, ry, c, y0=0, y1=H):
        for y in range(max(0, y0), min(H, y1)):
            for x in range(W):
                if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1:
                    g[y][x] = c

    def box(x0, y0, x1, y1, c):
        for y in range(max(0, y0), min(H, y1)):
            for x in range(max(0, x0), min(W, x1)):
                g[y][x] = c
    if name == "lamp":
        oval(132, 92, 26, 48, 0x32)
        oval(134, 94, 20, 38, 0x34)
        for x in range(0, 64):                              # the beam
            d = (64 - x) * 14 // 64
            box(x, 30 - d, x + 1, 34 + d, 0x18)
            box(x, 31 - d // 2, x + 1, 33 + d // 2, 0x1C)
        oval(72, 62, 40, 12, 0x04)
        oval(72, 60, 36, 9, 0x08)
        oval(72, 51, 14, 8, 0x0A)
        oval(68, 32, 5, 10, 0x96)
        oval(68, 32, 3, 6, 0x9C)
        for x, y in ((8, 74), (22, 86), (30, 8), (92, 12), (112, 24), (48, 82), (100, 84), (150, 20)):
            box(x, y, x + 4, y + 2, 0x0A)
            box(x + 4, y, x + 5, y + 2, 0x1C)
    elif name == "basket":
        oval(80, 28, 26, 26, 0x92)
        oval(80, 28, 22, 22, 0x82)
        oval(80, 50, 18, 26, 0x16)
        oval(80, 50, 14, 21, 0x1A)
        oval(80, 44, 7, 11, 0x0E)
        oval(80, 44, 4, 7, 0x9A)
        for y in range(62, 96):
            d = (96 - y) // 6
            box(48 - d, y, 112 + d, y + 1, 0x24 if y // 4 % 2 else 0x26)
        box(40, 60, 120, 64, 0x28)
        oval(34, 76, 14, 10, 0x0C)
        oval(126, 76, 14, 10, 0x0C)
        box(0, 70, 24, 96, 0x54)
        box(136, 70, 160, 96, 0x54)
    else:
        for x in range(0, 160, 8):
            box(x, 0, x + 4, 60, 0x52)
        box(0, 76, 160, 96, 0x22)
        oval(72, 48, 18, 24, 0x12)
        oval(72, 48, 10, 14, 0x16)
        oval(72, 48, 4, 7, 0x1A)
        box(64, 62, 80, 76, 0x24)
        for x in (16, 32, 128, 144):
            box(x, 20, x + 14, 22, 0x16)
            for k in range(0, 14, 4):
                box(x + k, 20, x + k + 1, 48, 0x16)
            box(x, 46, x + 14, 48, 0x16)
        box(104, 48, 120, 84, 0x24)
        oval(112, 48, 6, 9, 0x0C)
    F["write_png"](ART / f"{name}.png", [[PAL[c] if c else (0, 0, 0) for c in r] for r in g])


if __name__ == "__main__":
    if "--placeholders" in sys.argv:
        for s in SCENES:
            if not (ART / f"{s}.png").exists():
                placeholder(s)
                print(f"drew a stand-in: art/story/{s}.png")
    elif "--preview" in sys.argv:
        to = Path(sys.argv[sys.argv.index("--preview") + 1])
        for s in SCENES:
            px = fit(s, load(s))[3]
            F["write_png"](to / f"{s}_preview.png", [[PAL.get(c, (0, 0, 0)) if c else (0, 0, 0) for c in r for _ in range(8)] for r in px for _ in range(4)])
    else:
        build()
