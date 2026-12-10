# Unused graphics: research notes

Both Genesis cartridges pack their sprite graphics with the same Konami LZ format, decoded in
[`tools/klz.py`](../tools/klz.py). Each block starts with a size word, then flag bytes read low bit first. The commands
are: literal; `$00`–`$7F` long copy (`$1F` ends the block); `$80`–`$BF` short copy; and a raw run above that.
Lethal Enforcers' decoder (`$1DD2`) copies from a 1 KB ring buffer; LE2's (`$538C`) copies back into the output.

Every offset in each ROM was tried, and blocks whose output matches their size header were kept: 2,157 in LE1 and
1,917 in LE2. A block counts as used if anything points at it: an absolute pointer, a PC-relative `LEA`, LE1's
per-section background tables (from `$1B86`) or LE2's 10-byte record headers. Frames are laid out with the games' own
8-byte sprite mappings, in each object's own colours. An enemy's 9 colours come from a table (LE1 `$1361E`, LE2
`$14F0A`) chosen by the colour id in its object-type record (LE1 `$FCEE`, LE2 `$C63E`); the frames were matched to
types through their scripts and mappings. ○

○ read from the data: no script or code points at these. The layouts of LE1 groups C, E and G and of the LE2 frames
were matched by tile count.

## ★ Lethal Enforcers: 17 unused sprite frames

The 1993-08-13 beta's graphics are byte-identical to the final from `$14A86` on, and both use the same blocks.
So these frames were already cut in the beta.

| Group | Unused blocks | What the animation script does instead |
|-------|---------------|----------------------------------------|
| A | `$10A690`, `$10A878` (in-between frames of a figure) | script `$7B08E` jumps from `$10A48E` to `$10AA76` |
| B | `$113CAE`, `$113E4C`, `$113FF2`, `$1142EC` (arms-raised poses) | script `$7B9CA` shows `$113B34` three times instead |
| C | `$11A9CE` (an orange fireball: the explosion object, drawn with palette line 3's colours 10–15) | none |
| D | `$138E08` (crouching runner) | script `$7CA48` goes from `$138BF2` to `$1390BE` |
| E | `$148232`, `$148518`, `$1487C0` (full-body gunman, arms spreading) | script `$7F196` goes from `$1480CE` to `$148A4A` |
| F | `$1589D4`, `$159514` (motorcycle frames) | script `$7CEE8` alternates only `$15841C` and `$158F66` |
| G | `$16B858`, `$16BA76`, `$16BC7E`, `$16BE9A` (man in a suit gesturing: a whole 4-frame animation) | script `$80CBA` jumps from `$16B66E` to `$16C0A4` |

![Unused frames (yellow boxes) beside the used frames around them](images/le1md_unused_frames.png)

`$12BB44` is unreferenced too, but it's blank, so it isn't counted. (Earlier versions of these notes said 19
frames; the table has always listed 17.)

**Group G shown in game ✓.** The man in a suit (stage 4, section 0, sitting behind a car) plays `$16B0CA`–`$16B66E`
forward, holds, then plays them back (`$80CEC`). Pointing the play-back half at the four unused blocks, each held
`$30` frames, makes the game unpack each one into VRAM as its turn comes (logged at the decompressor, frames 1500,
1550, 1605 and 1656). The man then shows four poses that the used animation never shows. He's small and often
behind the hit splat, which is why an earlier comparison missed him. Changing the mapping long had no effect on
screen. Eight mappings right after the last used one (`$1FDB9C`–`$1FDC02`) are unreferenced, which fits frames
that were cut. Test: [`tools/tests/genesis_unused_suit.lua`](../tools/tests/genesis_unused_suit.lua).

![A used pose (control run), then the four unused frames in game, enlarged](images/genesis_unused_suit_ingame.png)

**★ Groups A, B, D, E and F shown in game too ✓.** Each group belongs to one object type, whose record is
`$FCEE` + (type − 1) × 32 with its spawn script at +4: A is type `$2E`, B `$9B`, D `$25`, E `$58`, F `$2D`. The
section wave tables (16-byte records, type word at +2) place them at 1-0 (D, wave 1), 1-1 (E, wave 0), 1-2 (F, wave 1;
A, last wave) and 4-3 (B, last wave, where the boss goes). Random play only reaches E's spot, and E's spawn script
doesn't use those frames, so the test patches scripts for all five and, for the other four, uses an assist: the
four 1-1 records that spawn type `$58` (wave 0, records 2, 8, 14 and 22) get the group's own type, which keeps its
own colours. Its spawn script then has its frame entries pointed at the unused blocks, `$30` frames each, as
for group G:

| Group | Type | Script entries patched | Unpacked in game (frame) |
|-------|------|------------------------|--------------------------|
| A | `$2E` | `$7B08E`, `$7B0A2`, `$7B0AC` | `$10A690` (1194), `$10A878` (1247) |
| B | `$9B` | `$7B9CA`–`$7B9E8` (4) | `$113CAE` (1194), `$113E4C` (1245), `$113FF2` (1293), `$1142EC` (1348) |
| D | `$25` | `$7CA98`, `$7CAB6` | `$138E08` (1194) |
| E | `$58` | `$7F0D8`, `$7F0E2`, `$7F0EC` | `$148232` (1198), `$148518` (1250), `$1487C0` (1307) |
| F | `$2D` | `$7CEE8`, `$7CF06` | `$1589D4` (1194), `$159514` (1249) |

The control runs (type swap only) spawned the same types in the same slots and unpacked none of these blocks. The
figure comes out of the doorway in each case: A in mid-step, B in another pose (small; the unpack log is the clearer proof), D crouching, E spreading his arms
and F's bike at another angle. With group G, every block in the table above has now been on screen except C's (the explosion's
fireball). Test: [`tools/tests/genesis_unused_frames.lua`](../tools/tests/genesis_unused_frames.lua).

![Each group: the control run's frame (left of each pair) beside the unused one at the same moment, enlarged](images/genesis_unused_frames_ingame.png)

## ★ Lethal Enforcers II: 3 unused sprite frames

- `$1549DE`: a cowboy drawing his gun (115 tiles, mapping `$1EFD6`), between the used `$15475E` and `$154EEE`.
- `$16DF88` and `$17183C`: the same falling pose at two sizes. Each is the last frame of a shot-down animation, right
  after the frames its script uses (`$16DB68`, `$171580`).

![Unused frames (yellow boxes) beside the used frames around them](images/le2md_unused_frames.png)

## Lethal Enforcers (Super Nintendo)

All Super Nintendo graphics go through one unpacker (`$80AFE5`, the same one the sound driver uses). It streams into a
1 KB ring in WRAM, which is copied to VRAM by DMA; nothing is DMA'd straight from ROM. The format has no flag byte:
`$00`–`$7F` copy from the ring, `$80`–`$9F` literals, `$A0`–`$BF` literals interleaved with zeros, `$C0`–`$DF` a
repeated byte, `$E0`–`$FF` zero runs. A header bit marks bitplanes stored split. Load lists live in bank `$83`, and
stage tables in banks `$86` and `$81` feed the streamed animation frames.

Each ROM holds 1,485 compressed blocks. 1,475 have a pointer (any 3-byte pointer in banks `$80`–`$86`, or an
immediate address-and-bank pair). Banks `$86`–`$BF` are byte-identical in the USA, Europe and Japan ROMs, so all
three have the same unused blocks. ○

- **★ An unused 8-frame armoured-car animation** (`$A4AD32`, `$A4B1D8`, `$A4B680`, `$A4BB7B`, `$A4BEAC`,
  `$A4C1E9`, `$A4C41E`, `$A4C70D`). The game streams a redrawn set of the same eight poses stored right after it
  (`$A4C9F3`–`$A4E841`, from records `$86A218`–`$86A30F`). The poses match but most tiles differ, so the unused set
  looks like an earlier drawing of the vehicle. Nothing points at it: no 3-byte pointer to any of the eight. ✓ (bytes)
- **★ Japanese gun-check text in every region** (`$89A834`, 2bpp): 照準セット チェック, 2Pトリガーを引く,
  ターゲットの中心を狙って ("aim set check", "pull the 2P trigger", "aim at the centre of the target"). All three ROMs
  load it to VRAM (list `$8383BC`), but only the Japanese tilemap uses it; the USA and Europe ROMs show "ADJUST AIM"
  in the Latin font there.
- `$8BFAEA` unpacks to zeros, and `$BCF929` (the last block in bank `$BC`) looks more like sound data than tiles.

The armoured car belongs to **mission 3 (the airport), section 2**: the spawn list for that section (`$85B616`) holds
one object of animation set `$14`, the only use of sets `$14`/`$15`. That section loads one special object palette
(OBJ palette 2, from `$88E0DE`), which is a grey ramp; the car is shown in it below, though its sprite palette bits
weren't traced. ○

![Unused armoured-car frames (yellow boxes) beside the set the game streams, in the section's object palette](images/snes_unused_car.png)

![The Japanese gun-check text (2bpp), with the armoured-car frames in grey](images/snes_unused_gfx.png)

## Arcade

Sprites first; background tiles are further down. LE1's sprites are 6bpp 16×16 tiles in `191a04`–`a06` (the
K053245 swaps code bits 1–4 before lookup); objects come from a kind table at `$F824`, with action tables, 4-byte
animation steps and two frame formats per bank, and 64-colour palettes in bank 18. LE2's are 8bpp tiles in
`312a08`–`a11`, with a 67-entry kind table (`$2254A4` in EAA), 8-byte animation steps and 8-byte frame parts; its
palettes are in the program ROM (below), but the sheet is still grey. A code counts as used if any animation table or
special table reaches it.
LE1 has 15,218 non-blank codes, 626 unreached; LE2 has 31,691, 518 unreached. Most of LE1's leftovers are font,
test-pattern and HUD pieces drawn by code, which aren't claimed here. ○

- **★ LE1: a crouching, running gunman in a suit** (bank 7, frame `$06CE`, codes `$2D1D`–`$2D2A`), between two used
  frames of the same animation. Nothing points at it and its tiles are used nowhere else.
- **★ LE1: eight frames of a ski-masked robber leaning out to fire** (bank 2, `$1608`–`$176B`, codes
  `$1F60`–`$1F9B`): an arm reaching out with a pistol and a muzzle flash, then head-and-gun pieces, between used
  robber frames.
- **★ LE1: a whole character with no frame data**: 77 tiles (`$2956`–`$29A2`) of a man in sunglasses and a long coat
  in about six poses, probably a walk. No frame anywhere uses them. Smaller orphan tile sets show a rifleman, a
  purple-clad figure, legs in red, and a soldier (colours borrowed from neighbouring codes).
- **LE1 effects bank:** a 4-frame debris or glass-shard animation, a large embossed disc and a hat, none referenced
  (grey: palette unknown). Bank 24 also has an unreferenced soldier and a near-duplicate of a cook with his hands up.
- **★ LE2: a cowboy turning with his rifle raised** (`$25F306`), the in-between frame just before a used one; 22 of
  its tiles are used nowhere else. Also partial leftovers: an old bearded prospector with his arms up, a lying body,
  half a desert rock, and smoke effects. Now drawn in game, below.
- **LE2's debug sprite font** (`$0000`–`$007F`) has labels reading FIX VRAM, VRAM A, VRAM B, OBJ, G, E and P,
  apparently for a memory or graphics viewer among the debug tools. Some of it is drawn, so it's a lead, not proof.
- **Revisions:** all LE1 sets share their graphics ROMs. The earliest (`lethalenux`) uses a different rating-word
  sprite, and the Japanese set's tables drop the INNOCENT VICTIM banner frame (whether it shows another way wasn't
  checked). LE2's three sets reference the same sprites.

![Unused arcade sprites (yellow boxes) beside the used frames around them](images/arcade_unused_gfx.png)

### Background tiles ○

Both boards draw their photographic backgrounds with a K056832 tilemap chip from 8bpp 8×8 tiles: LE1's 65,536 in
`191a07`–`a10` (two 4bpp halves, `a08`/`a10` and `a07`/`a09`, combined), LE2's 131,072 in `312a12`–`a15`. Scenes are
stored as rectangles of consecutive tile codes, 36 tiles (one 288-pixel screen) wide in LE2; nothing in the program
ROM maps them tile by tile.

To find tiles nothing draws, MAME runs read the chip's whole video RAM every 20 frames and logged every tile code on
screen. Random play gets nowhere in LE1 (it loses the first stage and goes back to attract, so no new tiles after the
first minute). LE2 went further: five runs, three with the STAGE SELECT DIP switch on, reached about 51,600 of the
105,400 non-blank codes. Five more ten-minute runs, one started on each stage from the STAGE SELECT screen
([`tools/tests/le2_arcade_stages.lua`](../tools/tests/le2_arcade_stages.lua)), added only 985 codes: random fire doesn't get past each stage's
first sections ([`tools/tests/le2_arcade_tile_usage.lua`](../tools/tests/le2_arcade_tile_usage.lua)). ✓ Two
walks with the debug section skip ([`tools/tests/le2_arcade_walk.lua`](../tools/tests/le2_arcade_walk.lua), see
[le2_arcade.md](le2_arcade.md#-new-the-debug-section-skip-)) added 29,437 more, for 81,822 of 105,412 (78%). The
second walk hung after section 0E (a lost quick-draw with "YOU LOSE" drawn over the stats screen), so not every
section was reached and the rest still can't be called unused. ○ The unseen ranges, drawn by the game itself 36 tiles wide
([`tools/tests/le2_arcade_tile_view.lua`](../tools/tests/le2_arcade_tile_view.lua) overwrites the video RAM), are mostly scenery from stages the runs didn't reach (hills, building fronts), in palettes I could only guess.
So there's no find here. The tile ROMs' readable text (STAGE SELECT, the stage names, LEVEL 1–6) is the normal
stage-select screen.

### LE2's palettes, and the cowboy in colour ✓

LE2 keeps its palettes in the program ROM as plain 24-bit RGB triplets, which the game copies into palette RAM
(`$D90000`, one `00RRGGBB` long per colour). Palette RAM dumped every 10 seconds of attract mode held 731 different
16-colour groups; 398 of 400 sampled were found byte for byte in the program ROM, between `$2235A2` and `$276E22`.

That also gives the unused cowboy frame its colours, by letting the game draw it. `$25F306` belongs to kind 13
(TET in the 3-letter list), just before the first frame of action 5's animation (`$25F36A`). The test points
kind 13's action 0 at that animation, points its first step at `$25F306`, and spawns TET with the debug object
editor (mode 4). He appears half-turned with his rifle up, in his real colours. The object viewer (mode 5) draws
sprites black, so it can't show this.

![LE2's TET: the used first frame of action 5, then the unused frame](images/le2arc_unused_cowboy.png)

*Left, the used frame; right, the unused `$25F306`, both drawn by the game over the bank stage.*
Test: [`tools/tests/le2_arcade_unused_cowboy.lua`](../tools/tests/le2_arcade_unused_cowboy.lua).

## Not done

- **Group C (the explosion's fireball) in game.** Groups A, B, D, E, F and G are now shown (above).

- The LE2 Europe ROM; any uncompressed graphics outside these blocks.
- Which background tiles go unused on the arcade boards: LE2's walks reached 78% of the codes but not every
  section, and LE1 still needs a way to survive the first stage. LE2's palettes are found, but the LE2 sprite sheet isn't recoloured yet.
