# The ending's three pictures

Same format as Gamma Force's story panels. The story and its words: `docs/STORY.md`.
Concept art first, at any size and with any colours: aim for **about 3.3 to 1**
(1280 x 384). It gets cut down to the final format afterwards.

## The final format
| | |
|---|---|
| Size | **160 x 96**, each pixel twice as wide as tall (drawing at 320 x 96 in doubled pixels is fine) |
| Colours | The 7800's: `../atari7800.gpl`, or see `palette.png`. Others snap to the nearest |
| Background | **One colour** for the whole picture, free everywhere. Black suits all three |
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

## Putting them in
Save them here under the names above, over the stand-ins, and run `tools/build.sh`. It
prints each cell it had to change. `python3 tools/scenes.py --preview DIR` writes them as
the 7800 will show them.

## Already there
Lady Zill's portrait (`../faces/04_zill.png`): white piled hair, purple coat, pearls,
wicker basket. The portraits also serve for everyone coming aboard, so there's nothing
more to draw for that.
