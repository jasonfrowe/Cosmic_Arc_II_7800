#!/usr/bin/env python3
"""The portraits of the people at the starports, for bank 8 (talk.asm).

    tools/faces.py                 art/faces/NN_name.png -> src/gen/faces.asm
                                   (tools/build.sh runs it)
    tools/faces.py --placeholders  draw a stand-in for each PNG that's missing

A portrait is a PNG, 56 x 64 (square pixels), black and up to four colours.
They're drawn in MARIA's 320C mode, on the same lines as the 320A text: each
PAIR of pixels across (0-1, 2-3, ...) has one colour, and each of the two is
that colour or black. So colour detail is 28 across, black detail 56. Colours
snap to the nearest of the 7800's by eye (art/atari7800.gpl), or to the one
art/faces/colours.txt picks; two that snap to
the same one count once.

Standard library only: the build needs no Pillow.

The bank ($9000-$BFFF): a page holds one line of everything in its 4K block
(page p, line 15 - p), so a portrait is four 16-line cells of 14 bytes:
18 cells at $9000, 9 at $A080 (after half the 40-column font: the text; the
chart's tiles aren't needed), 18 at $B000. $9000 and $B000 are in MARIA's
"holes": talk.asm turns holey DMA off for the portrait's rows.
"""
import math
import re
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "art" / "faces"
W, H, CW = 56, 64, 14
PEOPLE = ["oma", "pell", "quill", "zill", "tender", "vane", "ansel", "juno", "duval", "marrow", "wren"]


def path(n):
    return ART / f"{n + 1:02d}_{PEOPLE[n]}.png"


def palette():
    pal = {}
    for ln in (ROOT / "art" / "atari7800.gpl").read_text().splitlines():
        m = re.match(r"\s*(\d+)\s+(\d+)\s+(\d+)\s+\$([0-9A-Fa-f]{2})", ln)
        if m:
            pal[int(m[4], 16)] = tuple(int(m[i]) for i in (1, 2, 3))
    return pal


def read_png(p):
    """rows of (r, g, b): 8-bit RGB(A) or grey, or a palette of 1-8 bits; not interlaced"""
    d = p.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n":
        sys.exit(f"{p}: not a PNG")
    i, idat, plte, trns = 8, b"", None, b""
    while i < len(d):
        n, t = struct.unpack(">I4s", d[i:i + 8])
        c = d[i + 8:i + 8 + n]
        if t == b"IHDR":
            w, h, bits, ct, _, _, inter = struct.unpack(">IIBBBBB", c)
        elif t == b"PLTE":
            plte = [tuple(c[k:k + 3]) for k in range(0, n, 3)]
        elif t == b"tRNS":
            trns = c
        elif t == b"IDAT":
            idat += c
        i += n + 12
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    if inter or (bits != 8 and ct != 3) or bits > 8:
        sys.exit(f"{p}: save it as a plain 8-bit PNG (not interlaced)")
    raw, bpl, bpp = zlib.decompress(idat), (w * ch * bits + 7) // 8, max(1, ch * bits // 8)
    prev, rows = bytearray(bpl), []
    for y in range(h):
        f, ln = raw[y * (bpl + 1)], bytearray(raw[y * (bpl + 1) + 1:(y + 1) * (bpl + 1)])
        for x in range(bpl):
            a = ln[x - bpp] if x >= bpp else 0
            b, c = prev[x], prev[x - bpp] if x >= bpp else 0
            if f == 1:
                v = a
            elif f == 2:
                v = b
            elif f == 3:
                v = (a + b) // 2
            elif f == 4:
                q = a + b - c
                v = min((abs(q - a), 0, a), (abs(q - b), 1, b), (abs(q - c), 2, c))[2]
            else:
                v = 0
            ln[x] = (ln[x] + v) & 255
        prev = ln
        row = []
        for x in range(w):
            if ct == 3:
                k = (ln[x * bits // 8] >> (8 - bits - (x * bits) % 8)) & ((1 << bits) - 1)
                row.append((0, 0, 0) if k < len(trns) and trns[k] < 128 else plte[k])
            else:
                s = ln[x * ch:x * ch + ch]
                if ch in (2, 4) and s[-1] < 128:
                    row.append((0, 0, 0))
                else:
                    row.append((s[0],) * 3 if ch < 3 else tuple(s[:3]))
        rows.append(row)
    return rows


def write_png(p, rows):
    raw = b"".join(b"\0" + bytes(v for px in r for v in px) for r in rows)

    def chunk(t, c):
        return struct.pack(">I", len(c)) + t + c + struct.pack(">I", zlib.crc32(t + c))
    p.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", len(rows[0]), len(rows), 8, 2, 0, 0, 0))
                  + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def oklab(c):
    r, g, b = ((v / 255 / 12.92) if v <= 10 else ((v / 255 + .055) / 1.055) ** 2.4 for v in c)
    l, m, s = ((x * r + y * g + z * b) ** (1 / 3) for x, y, z in
               ((.4122214708, .5363325363, .0514459929), (.2119034982, .6806995451, .1073969566), (.0883024619, .2817188376, .6299787005)))
    return (.2104542553 * l + .7936177850 * m - .0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + .4505937099 * s,
            .0259040371 * l + .7827717662 * m - .8086757660 * s)


def nearest(c, pal):
    """The 7800 colour nearest to c by eye (OKLab), the hue first: its dark
    colours are strong ones, so by plain distance a muted navy or purple came
    out grey."""
    L, a, b = oklab(c)
    chroma = math.hypot(a, b)

    def far(k):
        l2, a2, b2 = oklab(pal[k])
        ch2 = math.hypot(a2, b2)
        hue2 = max(0, (a - a2) ** 2 + (b - b2) ** 2 - (chroma - ch2) ** 2)      # (the hue's part of the distance)
        lost = max(0, chroma - ch2)                                             # (colour lost counts more than gained)
        return (L - l2) ** 2 + 3 * hue2 + (4 * lost ** 2 if lost else .4 * (chroma - ch2) ** 2)
    return min((k for k in pal if k & 15), key=far)


def picked():
    """art/faces/colours.txt: {(portrait, (r, g, b)): the 7800's colour}"""
    out = {}
    for ln in (ART / "colours.txt").read_text().splitlines():
        if t := ln.split("#")[0].split():
            out[t[0], tuple(bytes.fromhex(t[1]))] = int(t[2][1:], 16)
    return out


def encode(p, pal, pick):
    """(4 colours, 64 rows of 14 bytes): a byte is D7 D6 the first pair's two
    pixels, D3 D2 its colour; D5 D4 and D1 D0 the second pair's"""
    rows = read_png(p)
    if len(rows) != H or len(rows[0]) != W:
        sys.exit(f"{p.name}: {len(rows[0])} x {len(rows)}, should be {W} x {H}")
    near = {c: k for (who, c), k in pick.items() if who == p.stem[3:]}

    def snap(c):
        if c not in near:
            near[c] = 0 if max(c) < 24 else nearest(c, pal)
        return near[c]
    px = [[snap(c) for c in r] for r in rows]
    cols = sorted({c for r in px for c in r if c})
    if len(cols) > 4:
        sys.exit(f"{p.name}: {len(cols)} colours besides black ({', '.join(f'${c:02X}' for c in cols)}), at most 4")
    out = []
    for y, r in enumerate(px):
        pairs = []
        for x in range(0, W, 2):
            a, b = r[x], r[x + 1]
            if a and b and a != b:
                sys.exit(f"{p.name}: line {y}, pixels {x}-{x + 1}: two colours in one pair (one of them must be black, or both the same)")
            pairs.append(((2 if a else 0) | (1 if b else 0), cols.index(a or b) if a or b else 0))
        out.append([(p0 << 6) | (p1 << 4) | (c0 << 2) | c1 for (p0, c0), (p1, c1) in zip(pairs[::2], pairs[1::2])])
    return cols + [0] * (4 - len(cols)), out


# where the five creatures a job may ask for go (tools/gfx.py's frame of
# each, one at most 6 high, twice the size): the last cell and two ends of pages. (The glider's
# last: its top line, blank, is where the bank ends.)
BEASTS = [0xB000 + CW * 17, 0xB000 + CW * 17 + 4, 0xB000 + CW * 17 + 8, 0x90FC, 0xB0FC]
BEAST_FRAME = [1, 1, 0, 1, 0]


def build():
    pal = palette()
    pick = picked()
    faces = [encode(path(n), pal, pick) for n in range(len(PEOPLE))]
    font = [int(v) for ln in (ROOT / "src" / "asm" / "font320.asm").read_text().splitlines()
            if ln.strip().startswith(".byte") for v in ln.split(None, 1)[1].split(",")]
    mem = bytearray(0x3000)                                     # $9000-$BFFF
    for p in range(16):
        mem[0x1000 + p * 256:0x1080 + p * 256] = bytes(font[p * 256:p * 256 + 128])
    cells = [0x9000 + CW * k for k in range(18)] + [0xA080 + CW * k for k in range(9)] + [0xB000 + CW * k for k in range(18)]
    at = []
    for n, (_, rows) in enumerate(faces):
        for c in range(4):
            a = cells[n * 4 + c]
            at.append(a)
            for ln in range(16):
                o = a - 0x9000 + (15 - ln) * 256
                mem[o:o + CW] = bytes(rows[c * 16 + ln])
    for k, a in enumerate(BEASTS):                              # the creatures, over their names
        px = read_png(ROOT / "src" / "gfx" / f"creature{k * 4 + BEAST_FRAME[k]:02d}.png")
        px = [r for r in px if any(max(p[:3]) for p in r)]      # (its feet 4 lines above the name)
        px = [[(0, 0, 0)] * 8] * (6 - len(px)) + px + [[(0, 0, 0)] * 8] * 2
        for ln in range(16):                                    # (a planet's pixel: 4 x 2 here, 320A)
            bits = "".join("1111" if any(p[:3]) else "0000" for p in px[ln // 2])
            o = a - 0x9000 + (15 - ln) * 256
            assert not any(mem[o:o + 4]) and (o + 4 <= len(mem) - 4 or "1" not in bits)
            mem[o:o + 4] = int(bits, 2).to_bytes(4, "big")
    out = ["; Generated by tools/faces.py from art/faces. Do not edit.",
           "; The font's text half and the 11 portraits, $9000-$BFFF (bank 8).",
           "; (The tables are in facetab.asm.)"]
    end = len(mem) - 4                                          # (the bank's last bytes: 7800basic's)
    for k in range(0, end, 32):
        out.append("    .byte " + ",".join(str(v) for v in mem[k:min(k + 32, end)]))
    gen = ROOT / "src" / "gen"
    gen.mkdir(parents=True, exist_ok=True)
    (gen / "faces.asm").write_text("\n".join(out) + "\n")
    tab = ["; Generated by tools/faces.py. Do not edit.",
           "; each portrait's four cells (top first), and its four colours"]
    for name, f in (("tk_flo", lambda a: a & 255), ("tk_fhi", lambda a: a >> 8)):
        tab.append(f"{name}")
        for n in range(len(faces)):
            tab.append("    .byte " + ",".join(str(f(a)) for a in at[n * 4:n * 4 + 4]))
    tab.append("tk_fcol")
    for cols, _ in faces:
        tab.append("    .byte " + ",".join(f"${c:02X}" for c in cols))
    tab.append("; the creatures (kinds 0-4): 4 bytes x 16 lines each")
    for name, f in (("tk_blo", lambda a: a & 255), ("tk_bhi", lambda a: a >> 8)):
        tab.append(f"{name} .byte " + ",".join(str(f(a)) for a in BEASTS))
    (gen / "facetab.asm").write_text("\n".join(tab) + "\n")
    print(f"faces: {len(faces)} portraits, {len(set(at))} cells of {len(cells)}")


# ---- stand-ins until the concept art is ready: a bust and one feature each ----
def placeholder(n):
    #          skin (light, shade), hair, clothes
    looks = {"oma": (0x2C, 0x26, 0x0A, 0x84), "pell": (0x3D, 0x36, 0x24, 0xC6), "quill": (0x26, 0x22, 0x04, 0x9C),
             "zill": (0x0F, 0x3C, 0x0A, 0x54), "tender": (0x1C, 0x16, 0x06, 0x98), "vane": (0x2C, 0x26, 0x0E, 0x32),
             "ansel": (0x24, 0x22, 0x1E, 0x62), "juno": (0x26, 0x22, 0x0E, 0x44), "duval": (0x3C, 0x36, 0x02, 0x46),
             "marrow": (0x36, 0x32, 0x0A, 0x04), "wren": (0x2A, 0x24, 0x34, 0xA6)}
    who = PEOPLE[n]
    pal = palette()
    c = [(0, 0, 0)] + [pal[k] for k in looks[who]]
    LIGHT, SHADE, HAIR, CLOTH = 1, 2, 3, 4
    g = [[0] * W for _ in range(H)]

    def put(x, y, v):                                           # (a pair at a time, but black)
        if 0 <= x < W and 0 <= y < H:
            if v == 0:
                g[y][x] = 0
            else:
                g[y][x & ~1] = g[y][x | 1] = v

    def oval(cx, cy, rx, ry, v, y0=0, y1=H):
        for y in range(max(0, y0), min(H, y1)):
            for x in range(W):
                if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1:
                    put(x, y, v)

    def box(x0, y0, x1, y1, v):
        for y in range(y0, y1):
            for x in range(x0, x1):
                put(x, y, v)

    def ring(cx, cy, r, v, t=1.2):
        for y in range(H):
            for x in range(W):
                if abs(((x + .5 - cx) ** 2 + (y + .5 - cy) ** 2) ** .5 - r) < t / 2 + .3:
                    put(x, y, v)
    if who == "tender":                                         # a machine: a drum head, one eye
        oval(28, 68, 26, 18, SHADE)
        box(24, 40, 32, 54, HAIR)
        box(12, 10, 44, 42, LIGHT)
        box(12, 38, 44, 42, SHADE)
        oval(28, 25, 11, 11, 0)
        oval(28, 25, 8, 8, CLOTH)
        oval(25, 22, 2, 2, LIGHT)
        box(26, 2, 30, 10, HAIR)
        for x in (16, 40):
            for y in (14, 34):
                put(x, y, 0)
        return [[c[v] for v in r] for r in g]
    if who in ("wren", "zill", "juno"):                         # long hair behind
        oval(28, 28, 19, 24, HAIR)
        box(10, 28, 46, 50, HAIR)
    oval(28, 70, 27, 20, CLOTH)
    box(22, 40, 34, 54, SHADE)
    oval(28, 28, 14, 18, LIGHT)
    if who not in ("ansel", "marrow"):
        oval(28, 17, 16, 12, HAIR, 0, 18)
    if who == "oma":
        oval(28, 7, 7, 6, HAIR)
    for ex in (22, 34):                                         # eyes, brow, nose, mouth
        box(ex - 2, 26, ex + 2, 28, 0)
    box(27, 30, 29, 35, SHADE)
    for x in range(23, 33):
        put(x, 39, 0)
    if who in ("oma", "vane"):
        ring(21, 27, 5, CLOTH)
        ring(35, 27, 5, CLOTH)
    if who == "vane":
        box(18, 11, 38, 14, CLOTH)
    if who == "pell":
        box(42, 14, 46, 32, CLOTH)
        box(16, 12, 40, 17, CLOTH)
    if who == "quill":
        for k in range(8):
            put(36 + k // 2, 32 + k, 0)
            put(40 + k // 2, 30 + k, 0)
        box(24, 54, 32, 64, LIGHT)
    if who == "zill":
        for k in range(9):
            oval(16 + 3 * k, 52 + (4 - abs(4 - k)), 1.6, 1.6, LIGHT)
        oval(28, 6, 10, 7, HAIR)
    if who == "ansel":
        oval(35, 27, 6, 6, HAIR)
        oval(35, 27, 3, 3, 0)
        oval(28, 56, 13, 6, SHADE)
    if who == "juno":
        for y in range(34, 62):
            box(42, y, 46 + (y // 3) % 2 * 2, y + 1, HAIR)
        box(18, 58, 24, 62, 0)
    if who == "duval":
        for k in range(8):
            put(27 - k, 36 - k // 3, HAIR)
            put(28 + k, 36 - k // 3, HAIR)
        box(14, 4, 42, 14, CLOTH)
    if who == "marrow":
        for y in range(4, 58):
            for x in range(W):
                d = ((x + .5 - 28) / 21) ** 2 + ((y + .5 - 32) / 29) ** 2
                e = ((x + .5 - 28) / 13) ** 2 + ((y + .5 - 32) / 19) ** 2
                if d <= 1 < e:
                    put(x, y, HAIR if x < 14 else CLOTH)
        box(18, 20, 38, 24, 0)
    if who == "wren":
        box(24, 52, 32, 60, SHADE)
        box(22, 58, 34, 60, LIGHT)
    return [[c[v] for v in r] for r in g]


if __name__ == "__main__":
    if "--placeholders" in sys.argv:
        ART.mkdir(parents=True, exist_ok=True)
        for n in range(len(PEOPLE)):
            if not path(n).exists():
                write_png(path(n), placeholder(n))
                print("drew", path(n).name)
    else:
        build()
