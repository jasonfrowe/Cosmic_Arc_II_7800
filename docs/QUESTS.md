# Quests: people, standing and the ending

> Draft, 2026-12-23. Built so far: the blinker fix, the TALK screen, paid jobs, the
> standing they move, amends, Lady Zill's thefts and pirates, favours, keepsakes and
> their achievement. The story too: STORY.md. See section 7.
> Numbers are starting points for playtesting.

**Decided:** there's an ending. The dying star is story only: no timer ends the
game. Each person has a standing with you (POOR, STRANGER, TRUSTED, FRIEND) and
an alignment (good, neutral, evil); some quests stay locked until your standing is
good. Good and evil people are paired off: working for one puts you out of favour
with the other. POOR standing is mended with free jobs. FRIENDS give keepsakes,
which count toward an achievement; a few come with a hull upgrade. Creatures already in stasis count toward a quest.
One quest at a time, kept in the saved voyage. Placeholder portraits until the
concept art is ready.

## 1. Standing

Standing is **how much one person trusts you to do what you said**. Each of the
11 people keeps their own, 0 to 30 points, starting at 8. The player sees only
the level:

| Level | Points | What it means |
|---|---|---|
| POOR | 0-3 | No paid work, only amends (below) |
| STRANGER | 4-13 | Ordinary jobs. Everyone starts here |
| TRUSTED | 14-23 | Hard jobs, their **favour** (section 3), their part of the story |
| FRIEND | 24-30 | A quarter more pay, and a **keepsake**, once |

**What moves it**

| | Points |
|---|---|
| An ordinary job done | +2 |
| A hard job done | +3 |
| A parcel handed over: the person who receives it | +1 |
| Amends made | to 8 |
| An ordinary job done for their **opposite number** (below) | -1 |
| A hard job done for their opposite number | -2 |
| A job given up, at any port | -2 |
| The Ark lost with a job in hand | -2 |
| The deadline missed (a parcel is spoiled and leaves the holds) | -4 |

So three jobs make a STRANGER trust you, and four hard ones after that make a
FRIEND. Missing the same stranger's deadline twice makes it POOR. (Halved after the
first playtest: it moved too fast. There was a bonus for quick work too, but a full
stasis earned it on the spot.)

**Rules**
- Below a level's points, the level goes, with its jobs and its favour.
- Turning down an offer costs nothing. Trading, bounties and time passing don't
  change standing: only jobs do, so the player always knows why it moved.
- Every change is said on the screen: `PELL: STANDING UP. NOW TRUSTED`.

### Alignment: four pairs
Each good person has an opposite number among the evil ones:

| Good | Evil | What's between them |
|---|---|---|
| **Dr Quill** | **Lady Zill** | Zill's pets end up on Quill's table |
| **Pell** | **Juno Kesh** | Every form Pell files is a cargo Juno has to hide |
| **Sister Ansel** | **Sango Duval** | He sells tickets to the end of the world. She'd rather he didn't |
| **Wren Adair** | **Marrow** | Marrow sold the map to the Ark's vault |

**Neutral:** Oma Brisk, Tender Six, Hollis Vane. Nobody minds work done for them.

A job for one of a pair costs standing with the other, and only with them. It can
take them all the way to POOR: from the start, five ordinary jobs for Dr Quill
leave Lady Zill in a temper, and her pirates out looking for you. Three (enough for
Quill to trust you) don't. So who to work for, and how far, is a real choice, and
amends are the way back.

Evil jobs **pay half as much again**: that's the temptation. The story leans on
good and neutral people, so evil work is richer but slows the ending. It never
closes it.

### Amends (built 2026-12-23)
A person in POOR standing offers one free job. It pays nothing and has no last day,
and giving it up costs nothing, so it can't be failed:

| | |
|---|---|
| Donation | 1,000 credits in safe space, 1,500 core, 2,000 mid-rim, 3,000 outer rim: given there and then |
| Delivery | A parcel to a port, unpaid (who it's for thinks 1 better of you) |
| Creatures | Two of one kind |
| Pirates | Destroy 5, 6, 8 or 9 of them, by tier, from when it's taken; then report |

Each person has two that suit them, and asks for one or the other on each visit:

| | |
|---|---|
| Creatures or a donation | Dr Quill, Lady Zill, Sister Ansel, Sango Duval |
| A delivery or a donation | Oma Brisk, Pell, Hollis Vane |
| A delivery or pirates | Tender Six, Juno Kesh |
| Pirates or a donation | Marrow |
| Creatures or pirates | Wren Adair |

Amends take the job slot (all but a donation). They lift the person back to a
STRANGER's 8 points, cost nothing with the opposite number, and then that person has
no more work until the next ten stardates. Losing the Ark loses a parcel, at no cost;
creatures and pirates can still be brought or destroyed.

## 2. Jobs (built 2026-12-23)

| | Specimens | Courier |
|---|---|---|
| Task | Bring creatures of the kinds named | Take a parcel to a named port |
| Done | Back with the same person | On docking there |
| Holds | What the creatures take anyway | 2, 3 or 4, by size |
| Ordinary | 2 or 3, of one or two kinds | 2 or 3 holds, up to 8 warps |
| Hard | 3 different kinds, the rarer ones | 4 holds, into the outer rim |
| Pay | Twice their usual bounties here | 50, + 40 a warp, + 30 a hold |

Evil people pay half as much again; a FRIEND a quarter more.

- **Time** is in stardates (warps): twice the shortest route, plus 4. For
  specimens, the route is to the nearest planet whose level has the kind, and back
  (the longest, of several kinds), with 6 more, and 4 for each creature.
  Arriving on the last day counts.
- **Hard jobs** are three in four of what a TRUSTED or a FRIEND is offered.
- **A parcel** goes to a port 2 to 8 warps away (a hard one, to any of the outer
  rim's three). Docking there delivers it, and opens the TALK screen to say so.
- **The destination** (for specimens, the person's own port) is a blinking `!` on
  the star chart, even if not yet visited.
- **Offers change with every visit.** Asking again on the same visit gets the same
  one; coming back gets another, and for specimens at least one kind that wasn't in
  the last lot, so a job can't be seen, fetched for, and then taken. Creatures
  already in stasis do count: keeping it full is good planning.
- **A job finished, failed or given up** closes that person's offers until the next
  ten stardates (0050, 0060 ...).
- **Blinkers** are never asked for in a job: only the story needs them.
- **The BOUNTY tab** marks a kind the job needs, so it isn't sold by mistake:
  `GLIDER   01/2 JOB`. Kept pairs don't count.

## 3. The cast

Ports are numbered in order of sector, so each person always lives in the same
part of the galaxy, though the sector changes with every voyage. Names fit 12
characters; a line of talk is up to 38.

| # | Where | Who | Side | Jobs | Favour, when TRUSTED | Keepsake, from a FRIEND |
|---|---|---|---|---|---|---|
| 1 | Home, sector 1 | **OMA BRISK**, dockmaster and banker | Neutral | Courier | Lose the Ark and keep a fifth of your credits, not a tenth | The key to the vault you robbed |
| 2 | Safe space | **PELL**, junior shipping clerk | Good | Courier | 3 more stardates on every courier job | Form Nine, framed |
| 3 | Safe space | **DR QUILL**, animal doctor | Good | Specimens | Kept pairs survive losing the Ark | A fang, pulled from his arm |
| 4 | Core | **LADY ZILL**, rich and bored | Evil | Specimens | A quarter more on her port's bounties | A jewelled collar in your size |
| 5 | Core | **TENDER SIX**, a dockyard machine | Neutral | Courier | Repairs at half price there | One of the Ark's first plates (**+ hull**) |
| 6 | Mid-rim, 16-23 | **HOLLIS VANE**, chartmaker | Neutral | Courier | Every port shown on your chart | His first chart, all wrong |
| 7 | Mid-rim, 24-31 | **SISTER ANSEL**, watcher of the star | Good | Both | Nebulae no more dangerous than open space | A smoked-glass lens |
| 8 | Mid-rim, 32-40 | **JUNO KESH**, smuggler | Evil | Courier | No encounters when leaving a port | A badge she cut off, and plating nobody will miss (**+ hull**) |
| 9 | Outer rim, 41-48 | **SANGO DUVAL**, showman | Evil | Specimens | His port's bounties don't fall as you sell | A front-row ticket, good for life |
| 10 | Outer rim, 49-56 | **MARROW**, bounty broker | Evil | Both | Pirates pay double | Your own wanted poster |
| 11 | Outer rim, 57-64 | **WREN ADAIR**, last of the Ark's crew | Good | Specimens | A blinker world shown on your chart | Her brass bell (**+ hull**) |

A keepsake is kept for good: losing the standing, or the Ark, doesn't take it. So
all 11 can be collected in one voyage, one of a pair and then the other. **+ hull** is one free
hull upgrade (500 credits if the hull is already at its most).

Built 2026-12-23, all of the table:
- A favour shows in gold under the person's standing, and works while it's TRUSTED or
  better. It goes if the standing does.
- A keepsake is given on the TALK screen, once the news of the job that did it is read.
- Hollis Vane's: ports never seen are on the chart as if visited, without their warps.
- Wren Adair's: one blinker world flashes on the chart, and is marked `BLINKERS`
  under the cursor.
- Pell's is for paid parcels, whoever they're from.

**1. Oma Brisk.** Seventies, broad, reading glasses on a chain, a ledger under
one arm. She logged your salvage claim and never asked what was in the vault.
> YOU SIGNED IN THE WRONG PLACE. SIGN
> HERE. AND HERE. NOW, ABOUT WORK.

**2. Pell.** Nineteen, uniform a size too big, stylus behind the ear. First
posting. Follows every rule and is thrilled to meet someone who doesn't.
> FORM NINE SAYS NO POACHERS. FORM TEN
> DOESN'T MENTION IT. SIGN FORM TEN.

**3. Dr Quill.** Fifties, sleeves rolled, bite scars to the elbow. Treats what
collectors throw away. Dislikes your work; needs your beam.
> I DON'T LIKE HOW YOU GOT THEM. I LIKE
> THAT THEY'RE ALIVE. KEEP IT THAT WAY.

**4. Lady Zill.** Seventies, tall, powdered, ropes of pearls, a lidded basket on
her arm with something moving in it. Bored since her fourth husband. Everything
you bring her is a new pet until the next one.
> OH, DARLING, IT BITES! I'LL TAKE TWO.
> WHATEVER BECAME OF THE LAST ONE?

She pays the best of anyone in the core, and **she can't be trusted**:
- **She steals** (built). Dock at her port and, one time in five, something is gone when
  you leave: a creature from stasis, or a tenth of the credits aboard (500 at
  most). At most once in ten stardates (and not in the voyage's
  first ten), whatever your standing. `ONE GLIDER LIGHTER. LADY ZILL WAVES.`
- **What she never takes:** the bank's savings (a reason to use it), kept pairs,
  the Relic, a parcel, a blinker, or a creature the job in hand needs.
- **She holds a grudge** (built). While her standing is POOR she pays pirates to find you:
  30 points more chance of an encounter (mid-rim: 45% to 75%) everywhere outside safe space, until you make
  amends. Hers are always creatures or a donation.

**5. Tender Six.** One round eye, mismatched arms, old yellow paint. Sold for
scrap generations ago, it still recognises your engine.
> YOUR LEFT COUPLING IS LOOSE. IT WAS
> LOOSE BEFORE. I REMEMBER THIS SHIP.

**6. Hollis Vane.** Sixties, thin, ink to the wrists, spectacles pushed up. Has
charted all 64 sectors and visited four.
> MY CHART SAYS THERE'S A WARP THERE. IF
> THERE ISN'T, DO WRITE. IF YOU CAN.

**7. Sister Ansel.** Ageless, shaved head, one lens over one eye. Her order has
measured the star every day for three hundred years.
> IT WAS DIMMER TODAY. IT IS ALWAYS
> DIMMER TODAY. TEA?

**8. Juno Kesh.** Fifties, silver braid, a pilot's jacket with the badges cut off.
Says she's retired. Knows every raider by name, and taught half of them.
> DON'T SHAKE IT. DON'T SCAN IT. AND IF
> IT STARTS HUMMING, HUM BACK.

**9. Sango Duval.** Forties, waxed moustache, a coat with too many buttons. Tours
the rim with a creature show that is always one act short.
> THEY HAVE SEEN HOPPERS HOP. BRING ME
> SOMETHING THAT MAKES THEM SPILL TEA.

**10. Marrow.** Heavy, hooded, one metal hand. Buys and sells pirate names from a
back table. Says very little.
> SIT. NOT THERE. THAT CHAIR'S PAID FOR.

**11. Wren Adair.** Thirties, patched pressure suit, a small brass bell at her
neck. Her family stayed by the vault to wait for the Ark. You took it.
> WE KEPT A LIGHT ON FOR THAT SHIP. YOU
> COULD HAVE KNOCKED.

## 4. The story

> `STORY.md` is the fuller draft (agreed 2026-12-23). Where they differ, it wins.

The manual already says the Ark was *stripped of its beacons*. **The Relic is the
last of them.** The beacon called survivors to the Ark. Lit again, it can lead
Alpha Ro's people out before the star goes.

| | Chapter | Given by | To do |
|---|---|---|---|
| 1 | The Old Ledger | Oma Brisk, TRUSTED | Carry the Ark's first logbook to Tender Six |
| 2 | What It Remembers | Tender Six, TRUSTED | Carry its memory core to Sister Ansel, who names the day the star will fail |
| 3 | Two by Two | Dr Quill, TRUSTED | Keep one of each of the five common kinds |
| 4 | The Last Beacon | Wren Adair, STRANGER or better | Bring her the Relic. Lady Zill offers 10,000 for it |
| 5 | The Ark | Wren Adair | A pair of all six kinds kept, then home to sector 1. The beacon is lit: the ending |

- Chapters have no deadline. One takes the quest slot, but can be set down and
  taken up again without losing standing.
- A chapter done stays done, whatever standing does later.
- After the ending the voyage goes on.
- **The Relic:** today the first port you dock at takes it for 5,000. From
  chapter 4 it would stay aboard until you choose. If it has already been sold,
  Lady Zill has it, and will sell it back: the story can never lock.
- The star dims as the chapters pass. It's never a clock: nothing ends the voyage.

### Blinkers (fixed 2026-12-23)
About one galaxy in four had no blinker planet, so PAIRS and SURVEY couldn't be
earned and chapter 5 couldn't have been finished. `gx_blink` (sector.asm) now makes
sure of one, in saved voyages too.

## 5. The screen (built 2026-12-23)

`TALK` is a tab at every port, after SHIPYARD, opening its own screen (40 x 12):

```
 TRADE  BOUNTY  SHIPYARD  TALK  BANK      row 0
 +-----+   DR QUILL                       rows 1-4: portrait, name,
 |     |   ANIMAL DOCTOR                  title, standing
 |     |   STANDING  TRUSTED
 +-----+
 I DON'T LIKE HOW YOU GOT THEM. I LIKE    rows 6-7: what they say
 THAT THEY'RE ALIVE.                      (their own words for each level)
           (glider)   (burrower)          row 8: what they look like
 WANTED: 2 GLIDERS, 1 BURROWER            row 9: the job, theirs or in hand
 BY 0060  PAYS 0540                       row 10: by when, the pay, holds, HARD
 FIRE: TAKE JOB   BUTTON 2: NEXT TAB      row 11
```

With a job in hand, row 10 is `FOR DR QUILL  1/3  BY 0060`, at every port, and row
11 offers `FIRE: HAND OVER` (its own person, all aboard) or `LEFT: GIVE UP JOB`
(asked twice). A job done or given up shows its news in place of the talk: the pay,
and whose standing moved (`DR QUILL STANDING UP: TRUSTED`).

The sector view shows the job on row 3 when there's no message:
`JOB: DR QUILL 1/3  BY 0060`, the date in red for the last two days. Too late, or
the Ark lost: `JOB LATE. STANDING DOWN: DR QUILL`.

What everyone says is in `story/people.txt`: edit it and rebuild.

**Portraits: `art/faces/NN_name.png`** (the user's, 2026-12-23; to change one,
replace the file and rebuild):
- **56 wide x 64 high**, square pixels.
- **Black and four colours**, different for each person. They snap to the 7800's
  by eye (`art/atari7800.gpl`); `art/faces/colours.txt` overrides one by hand.
- **Pixels go in pairs across** (0-1, 2-3 ...): a pair has one colour, and each of
  its two pixels is that colour or black. So colour detail is 28 across, but black
  outlines are as fine as 56.
- The background is black: anything black shows it.
- Head and shoulders, with one feature that reads when small (Oma glasses, Pell
  stylus, Quill scars, Zill pearls and basket, Tender Six its eye, Vane spectacles,
  Ansel lens, Juno braid, Duval moustache, Marrow hood, Wren bell).

## 6. Fitting it in

- **Saved:** `quest.asm`: 48 bytes at `$0140` (all used:
  the story's step is the last), and a chunk of each save slot's spare 128 bytes with
  its own mark and checksum. 1.0's voyages load, all strangers.
- **ROM:** the portraits, a font and the TALK screen's code fill bank 8 but for
  about 3.5K. The words are in bank 7 (4.8K free), the jobs' in banks 4 and 1, the story's pictures in bank 5.
- **Achievements** (built): KEEPSAKES, a gift from all 11, is the 17th, on a fifth row in
  the status panel's place. Its bits are in the people's block (`gs_ach3`).

## 7. Order of work
1. ~~Blinkers guaranteed~~ (done 2026-12-23).
2. ~~The TALK screen with a placeholder portrait, all 11 people, standing saved~~
   (done 2026-12-23, and the real portraits in).
3. ~~Specimens and courier jobs, offers, deadlines, alignment~~ (done 2026-12-23).
   **Playtest the pay, the time and how fast standing moves.**
4. ~~POOR standing and amends; Lady Zill's thefts and pirates~~ (done 2026-12-23).
5. ~~Favours, keepsakes, the achievements' fifth row~~ (done 2026-12-23).
6. ~~The story and the ending~~ (done 2026-12-23, but for the pictures). Then the manual.

## 8. Later
- Grudges for others in POOR standing, as Lady Zill's.
- Pirate hunts, supply runs and passengers as paid jobs.
