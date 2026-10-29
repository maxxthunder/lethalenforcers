# Lethal Enforcers (Sega CD): secrets report

Discs checked: USA, USA (Alt) and Japan ([below](#japanese-mega-cd-disc)). Their data tracks are identical (4,293 sectors, byte for byte), so the two dumps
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

## Japanese Mega-CD disc

A later build: volume date 1993-09-03 (US 1993-08-18), build T001 (US R001). The sector layout is the same, and only
six parts differ: the boot code, `SUBCODE`, `DEMO01`, `DATA11`, `DATA53` and `END01`. The PCM sound files and
`SYAGEKI` are byte-identical. There's no kana; the text is English, as on the US disc. Compared byte by byte and by
relocation-aware alignment, then run in BizHawk with the Japanese Mega-CD BIOS (v1.00s). ✓ seen in an emulator or
verified byte by byte · ○ read from the code

- **★ Stage 5-3 enemy turns restored** (`DATA53`). Japan adds four "turn around" script commands (`$0D`), each right
  after a "spawn child object" command, at `$469B2`, `$46AEA`, `$46C50` and `$46D86`. All four Genesis ROMs
  (including the beta) have them, so the US disc lost them and Japan puts them back. ✓ The handler (`SUBCODE`
  `$1DAE0`) flips the object's X direction. ○
- **★ New hit boxes on one stage 1-1 frame** (`DATA11` `$1F492`–`$1F4F1`). A tall body box and two side boxes become
  a lower-body box, a head box and an arm box, and the frame's sprite pieces move 2 px left. No Genesis ROM has this,
  so it's unique to the Japanese CD. ✓ Which character it belongs to wasn't identified.
- **Soft reset reworked.** The US checks A+B+C+Start in the main CPU's VBlank (`$FF0714`) and restarts. Japan drops
  that check. **In BizHawk, holding A+B+C+Start in a game sends the US disc back to the start (mode `$18042` → 0)
  and does nothing on the Japanese disc.** ✓ Japan instead points the BIOS reset vector (`$FFFD02`) at the restart
  and stops CD audio on reset. ○ BizHawk's Reset button sent both discs back to the BIOS (the US one to the
  Sega CD title, the Japanese one to the CD player), so that part wasn't confirmed.
  Test: [`tools/tests/segacd_jp_reset.lua`](../tools/tests/segacd_jp_reset.lua).

  ![Five seconds after holding A+B+C+Start in stage 1: the US disc is back at the Konami logo, the Japanese disc still in play](images/segacd_abcstart_us_jp.png)
- **Ending palette** (`END01` `$282BC`): one 16-colour line differs, and Japan's matches the Genesis carts. ✓ Whether
  the US colours look wrong on screen is unconfirmed.
- **Gun port setup:** port 2 is configured as `$30` in Japan and `$50` in the US (`$A1000B`). ○
- **Text:** "MEGA-CD STAFF" vs "SEGA-CD STAFF" (`END01` `$2F652`), "PUSH START" vs "PRESS START" (`DEMO01` `$3BAA2`),
  and "KONAMI CO.,LTD." vs "KONAMI,INC." on the legal screen. These are the same changes as between the Japanese
  and US cartridges. ✓
- **Stage select:** identical, two bytes earlier because of the shorter PUSH START. Patch `05` → `07` at disc
  `$5029AB` and `$502A01` (PRG-RAM `$3C9AB`, `$3CA01`). With stage 3, section 1 set, the game starts at the
  airport, as on the US disc. ✓

![The Japanese disc's ARCADE MODE menu, and stage 3 section 1 started through the patched options](images/segacd_jp_stage_select.png)
- No region-only debug, cheat or code features, and no blood or censorship changes.

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. Two 300-second runs of the USA disc, tracing the sub CPU (`:segacd:segacd_68k`), ran 9,964 distinct
instructions; a PRG-RAM dump taken in MAME maps them to code. The largest never-run code in `DEMO01` is the high-score
name entry (`$3D2C8`–`$3D740`: a 10 × 3 letter grid for both players, by pad or by gun when `$180FE` = 2), which random
play never earns. The other large hits are data decoded as code. Nothing new.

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
