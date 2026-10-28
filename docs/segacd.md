# Lethal Enforcers (Sega CD): secrets report

Discs checked: USA and USA (Alt). Their data tracks are identical (4,293 sectors, byte for byte), so the two dumps
differ only in the audio tracks, which I didn't compare. Method: data track extracted with the CHD reader from the
nbajam sessions, the Genesis text decoder ([`tools/letext.py`](../tools/letext.py)), 68000 disassembly of a
PRG-RAM dump, and BizHawk runs.

✓ entered in an emulator · ○ read from the game's data, not entered

## How the CD version is built

- `DEMO01.BIN` is the game program. It loads unchanged into PRG-RAM at `$28000`: its header is a table of
  `$28xxxx`–`$3Dxxxx` pointers, and the options text sits at file `$14BB9` = PRG-RAM `$3CBB9`.
- The game logic is the Genesis code, moved to the **sub CPU**. Its variables live in PRG-RAM `$018000`+ instead of
  `$FFA000`+: mode `$18042` (Genesis `$A042`), substate `$18044`, options cursor `$1807A` (Genesis `$A166`),
  pad 1 pressed `$18181` (Genesis `$A06D`).
- Text uses the same format as the Genesis cartridge. `END01.BIN` holds the ending credits; they add a "CD STAFF"
  section, MUSIC ARRANGE TAPPY and GUITAR PLAYER MOTOAKI FURUKAWA.

## Stage select: labels still in the options list ✓

This is the Genesis hidden stage select; the CD version was only known to contain its code. Two
things are new:

- **The labels survive.** The OPTION MODE strings still include STAGE (`$3CC04`) and SECTION (`$3CC0C`), as in the
  1993-08-13 Genesis beta; the retail cartridges dropped them. They're still not drawn, because the menu's label
  list at `$3CBAC` has five entries (DIFFICULTY to EXIT) and ends before them.
- **They still work.** Raising the cursor limit lets the cursor reach rows 5 and 6. Row 5 writes `$18092` (stage,
  0–5, default 1) and row 6 writes `$18094` (section, 0–4). The game starts where they say.

| Patch | PRG-RAM | `DEMO01.BIN` offset | Disc image (2048-byte sectors) | Change |
|-------|---------|---------------------|--------------------------------|--------|
| Cursor reaches rows 5–6 | `$3C9AD` | `$149AD` | `$5029AD` | `05` → `07` |
| Cursor drawn on rows 5–6 | `$3CA03` | `$14A03` | `$502A03` | `05` → `07` |

There's no Game Genie for Sega CD, and a Pro Action Replay patches main-CPU RAM rather than PRG-RAM, so in practice
this is an emulator RAM write or a disc patch.

![Options: normal, and with the cursor on the unlabelled row 6](images/segacd_options.png)

![Title, then the game starting at stage 3 section 1, and the control run's normal start](images/segacd_stage_select.png)

*Left: title menu. Middle: with stage 3 / section 1 set, the game starts partway into the airport stage. Right:
the control run starts at The Bank Robbery.*

Test: [`tools/tests/segacd_stage_select.lua`](../tools/tests/segacd_stage_select.lua) (`SET=false` for the control
run).

## The "Alt" disc: same audio, shifted ✓

The two US dumps have the same track layout (23 tracks, identical lengths) and a byte-identical data track. Every
audio track differs, but only in position: decoding the CHD audio hunks (FLAC) and comparing shows the Alt disc's
audio is the same samples **shifted by 1,411 stereo samples (about 32 ms)**. Track 2 and the middle of track 13 both
match exactly at that offset. So it's a different pressing or rip offset, not different content.

## Checked and found nothing

- **NO DAMAGE:** the Genesis beta's invincibility text and toggle aren't on the disc.
- **Button codes:** PRG-RAM had no button-sequence tables. The only runs of pad bits are in graphics data.
- **Sound check:** the normal Options entry; this version adds CD PLAY, PCM LOAD, PCM PLAY and FM PLAY rows.

## Notes for next time

- BizHawk runs from the CHD directly. Don't call `genesis.setlayer_*` on Sega CD: every screenshot came out black
  with it.
- The title screen is timing-sensitive. Pressing Start every 90 frames from frame 630, and stopping once
  `$18042` = 5, reaches the menu; other rhythms sat in the attract loop or went straight into a game.
- Writing `$18042` = 6 to jump to Options stalls the game. Go through the menu.
