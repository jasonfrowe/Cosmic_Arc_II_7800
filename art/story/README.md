# The story's five pictures

Three for the endings, and two for the opening (4 and 5 below).

Same format as Gamma Force's story panels. The story and its words: `docs/STORY.md`.
Concept art first, at any size and with any colours: aim for **about 3.3 to 1**
(1280 x 384). It gets cut down to the final format afterwards.

## The final format
| | |
|---|---|
| Size | **160 x 96**, each pixel twice as wide as tall (drawing at 320 x 96 in doubled pixels is fine) |
| Colours | The 7800's: `../atari7800.gpl`, or see `palette.png`. Others snap to the nearest |
| Background | **Black**, free everywhere (it also fills the screen round the picture) |
| Cells | A grid of 8 x 16 pixels, 20 across and 6 down: `grid_guide_4x.png`. **3 colours a cell**, besides the background |
| Colour groups | **6 groups of 3** for the whole picture. A cell uses one group |
| Moving light | A colour can pulse or change over time. **Give anything that glows colours of its own**, used nowhere else |

What reads well this small:
- One big subject, lit from one side, in strong silhouette.
- Faces at least 4 cells wide, or else only as silhouettes.
- No fine lines across: a pixel is wide. No lettering: the words go underneath.

## 1. `lamp.png`: the Ark calls (true ending)
**The feeling:** a lighthouse coming on after five lifetimes.
- **Must have:** the Ark, broad and low (a wide saucer, as in the game). The lamp blazing
  on top through a round **blue lens**, its beam sweeping to one edge. The dying star,
  large, low and dull red. **Small ships coming from every side.**
- **Nice to have:** the ships all different: tugs, rafts, a yacht. Port lights below.
- **Groups:** star reds; Ark greys; beam golds (glows); lens blues (glows); ship lights.
- **Moves:** the beam brightens, then the ships' lights come on a few at a time.

## 2. `basket.png`: what's in the basket (true ending, last picture)
**The feeling:** a small, quiet surprise.
- **Must have:** Lady Zill's gloved hands and pearls, holding the wicker basket open. **The
  creature looking up out of it**, the brightest thing there. A round cabin window behind.
- **Leave out:** her whole face. A chin and a smile is enough; it's his picture.
- **Groups:** her purples; pearls and glove whites; wicker browns; the creature (glows);
  window blues.
- **Moves:** he blinks. Draw his eyes in a colour of their own.

### The seventh creature
He's in no manifest, so he mustn't look like the six in the game, which are all small,
leggy and one colour. He's old, he's been in a basket for years, and he's content. Ideas:
1. **The Lamplighter** (my pick): a round, soft, owlish moth with **one big eye like the blue
   lens**, glowing faintly gold. He was the lamp's keeper: that's why he came with the lens.
2. **The Old Passenger:** a tiny, whiskery tortoise whose shell is shaped like the Ark. He
   was aboard the first time.
3. **Hardly seen:** two bright eyes in the dark and one paw on the lens's gold chain.

## 3. `drawing_room.png`: nobody comes (false ending)
**The feeling:** beautiful, expensive and lonely.
- **Must have:** a tall dark room with **the lamp lit on a table**, no lens in it, so its
  light is weak and yellow and stops at the curtains. **Cages** round the walls, small
  shapes inside. Lady Zill in a high-backed chair, **small, seen from behind**.
- **Nice to have:** a second chair, empty. A slit between the curtains with the red star.
- **Groups:** curtain purples; lamp yellows (glows, weakly); cage golds; chair browns; star reds.
- **Moves:** the lamp gutters, and settles lower.

## 4. `vault.png`: the vault (opening, first picture)
**The feeling:** somebody small, about to do something they shouldn't.
- **Must have:** a round vault door in the side of an asteroid, forced open. **The Ark
  inside**, huge and dark, only her edge catching the light. **You**, tiny, from behind,
  with a crowbar. **One small lit window** beside the door: Wren Adair's light, and the
  only warm colour in the picture.
- **Nice to have:** a brass bell by the window (it rings as you leave, and again in the
  story). Dust hanging in the doorway.
- **Groups:** rock greys; Ark greys; the window (glows); you.
- **Moves:** the window flickers. Later, a light comes on aboard the Ark.
- Keep the player a silhouette: no face, no telling who.

## 5. `away.png`: setting out (opening, second picture)
**The feeling:** too big a ship, and nobody at the wheel who knows how.
- **Must have:** the Ark under way, the same shape as in `lamp.png` but **with no lamp
  lit**: an empty socket on top. The vault small behind her, its window still lit. The
  dying star, large and dull red.
- **Nice to have:** a tiny figure at the window. Dust streaming off the hull.
- **Groups:** star reds; Ark greys; engine golds (glows); the window (glows).
- **Moves:** the engine catches, falters, catches.
- It's the pair of `lamp.png`: the same ship leaving in the dark, and coming home lit.
  Drawing the two together would pay off.

## Putting them in
All five are in (2026-12-23). `lamp`, `basket` and `away` had a few pixels tidied here, so
these copies are newer than the originals: change these, not those.

To replace one, save it here under its name above, and run `tools/build.sh`. It
prints each cell it had to change. `python3 tools/scenes.py --preview DIR` writes them as
the 7800 will show them.

## Already there
Lady Zill's portrait (`../faces/04_zill.png`): white piled hair, purple coat, pearls,
wicker basket. The portraits also serve for everyone coming aboard, so there's nothing
more to draw for that.
