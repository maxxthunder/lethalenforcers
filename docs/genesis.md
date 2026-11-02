# Lethal Enforcers (Genesis): secrets report

ROMs checked: USA, Europe, Japan, and the USA beta dated 1993-08-13. Method: 68000 disassembly
(`D:/repos/nbajam/tools/dis/m68k.py`), a text decoder ([`tools/letext.py`](../tools/letext.py)), a diff of every
string between versions, and BizHawk runs (`D:/repos/nbajam/tools/emu/bizhawk.py`).

✓ entered in an emulator · ○ read from the game's data, not entered

## ★ New: NO DAMAGE (1993-08-13 beta only) ✓

On the beta's title menu (ARCADE MODE: 1PLAYER GUN ... GUN ADJUST), press **C** on pad 1. "NO DAMAGE" appears next to
GUN ADJUST; press C again to turn it off. With it on, getting shot costs no life.

![NO DAMAGE on the beta menu](images/genesis_beta_nodamage_menu.png)

- Flag: `$FFA156` (word). Toggled at `$39E4` (title menu, C = pad bit 5 of `$A06D`), and also at `$19D6` during
  pause when `$A092` is set.
- Checked at `$4450`/`$452C` (P1/P2 life loss skipped), `$5152` (pause), `$5B20` and `$DA56` (credit counts, not traced further).
- Text "NO DAMAGE" at `$3AC0`, blanking string at `$3ACC`.
- Test: [`tools/tests/genesis_beta_nodamage.lua`](../tools/tests/genesis_beta_nodamage.lua). With C pressed the
  player still had full life (`$A09F` = 5) after 90 seconds of play; without it the player died and the game went back
  to the title.
- The retail USA, Europe and Japan ROMs have no reference to `$A156`, no text and no toggle: the life loss at
  `$43CC` (USA) is unconditional.

## Stage select (known) ✓

The known Game Genie codes ([GameHacking.org](https://gamehacking.org/game/15386)) decode as:

| Code | Version | Address | Change | Effect |
|------|---------|---------|--------|--------|
| A61T-BE36 | USA, Japan | `$2F3C` | `moveq #5` → `#7` | Options cursor reaches two more rows |
| A61T-BA6J | USA, Japan | `$2F88` | `moveq #5` → `#7` | Cursor drawn on those rows |
| A61T-BE5T | Europe | `$2F70` | same | |
| A61T-BA76 | Europe | `$2FBC` | same | |

The two rows' labels, "STAGE" and "SECTION", exist only in the beta (`$30E9`, `$30F2`). Retail ROMs have the
options code for them but no text: with the two patches, the cursor moves onto two blank rows below EXIT. ✓

![Options unpatched, then the cursor on the two blank rows](images/genesis_stage_select_rows.png)

Test: [`tools/tests/genesis_stage_select.lua`](../tools/tests/genesis_stage_select.lua) (patches the cartridge once the
title menu is up; patching at power-on blanks the screen).

**★ Labels restored (ROM patch) ✓.** Retail lost more than the text: the beta also draws the stage and section
numbers next to the labels (`$3032`/`$3040`, called from its options redraw), and retail dropped those calls. A patch
puts both back: it copies the beta's option-label table and strings (`$308C`–`$30F9`) to free ROM at `$1FF000` and
points the label `lea` (`$2EB6`) there, and swaps the redraw's `bsr $3028; rts` (`$2F94`) for a jump to a few
instructions that redraw and then print `$A170` and `$A172`+1 with retail's number routine (`$3DFA`, the beta's
`$3E7E`). With the two known codes and the master code, retail's Options shows STAGE and SECTION with their values,
as in the beta. It's too long for a Game Genie. Test:
[`tools/tests/genesis_stage_select_labels.lua`](../tools/tests/genesis_stage_select_labels.lua).

![Retail with the labels back: Options, stage 3, then section 2](images/genesis_stage_select_labels.png)

**Why patching at power-on blanks the screen:** every version (beta included) adds up the whole ROM at boot and
compares the sum with the header's checksum (`$18E`, compared at `$380`). On a mismatch it turns the screen red and stops. A
Game Genie changes what the console reads, so the sum fails too. The master code below skips the check
(`$384`: `beq` → `bra`); with it, every patch works from power-on (✓ BizHawk).

## ★ New: Game Genie codes ✓

Each one was entered from power-on in BizHawk with the master code, and checked against a control run.

| Effect | USA, Japan | Europe | Change |
|--------|-----------|--------|--------|
| **Master code** (needed for all of these) | CTBT-AA6E | CTBT-AA6E | `$384`: skip the ROM checksum |
| **NO DAMAGE**, player 1 | ABBT-BA8T | ABCA-BA2E | `$43D0` (EU `$4404`): life loss subtracts 0 |
| NO DAMAGE, player 2 | ABCA-BA7G | ABCA-BA84 | `$44A6` (EU `$44DA`) |
| **Infinite credits** | JBAT-AYW8 | JBAT-AYYW | `$415E` (EU `$4192`): the continue no longer takes a credit |
| **Infinite ammo**, player 1 | SBCT-AYXJ | SBCT-AYY6 | `$4568` (EU `$459C`): a shot no longer uses a bullet |
| Infinite ammo, player 2 | SBDA-AYV6 | SBDA-AYXT | `$463C` (EU `$4670`) |

NO DAMAGE does on the retail cartridges what the beta's hidden menu toggle did: the beta skips the same subtraction
(`$4450`) when `$A156` is set. In the tests, lives (`$A09F`) stayed at 5 for the whole run while the control run
died, a continue left credits (`$A094`) at 5 where the control dropped to 4, and ammo (`$A0AE`) stayed at 6 while
firing. The Europe codes were found by matching the code around each address; only the USA ones were run. Test:
[`tools/tests/genesis_codes.lua`](../tools/tests/genesis_codes.lua).

## The beta's pause route to NO DAMAGE ○

The beta also toggles NO DAMAGE with C at `$19D6` "when `$A092` is set". `$A092` is the pause window's flag (set when
the pause screen is drawn at `$50C2`, it switches the window plane at `$554`; retail has it too), so that's simply
**C while paused**. Nothing else sets it.

## Beta, retail and Sega CD stage scripts ○

- **Beta vs retail code:** aligning the two disassemblies instruction by instruction (`$200`–`$14A85`, with numbers
  masked) finds them 98.9% the same. Everything the beta has and retail lacks is already known: the NO DAMAGE toggle
  (`$39DC`, text at `$3AC0`), its pause-panel text and checks (`$19CE`, `$5100`–`$5150`), and the code that draws the
  stage select's labels and numbers (`$3032`–`$3050`). The other differing blocks are pointer tables and data that
  shifted. No other debug feature was removed.
- **Beta vs retail scripts:** the stage scripts (table `$EB02` in the beta, `$EA1A` in retail) are identical, apart from
  pointers that moved by `$E8`. No enemy, event or section was changed between the 1993-08-13 beta and release.
- **Sega CD vs Genesis:** the Sega CD keeps the same scripts in `SUBCODE.BIN` (`$31D0`–`$3FFF`), same stages and
  sections. The differences are sound and timing: the disc plays CD tracks with command 4
  (`0004 000A track 0002 8000`) and command 5, which the cartridge replaces with FM music (`0006 0006 008F`), and
  some wait lengths differ (`$5A` on CD, `$43` on cartridge). The per-command differences beyond those weren't read
  one by one; the earlier stage 5-3 finding ([segacd.md](segacd.md)) is the only enemy change known.

## Checked and found nothing

- **Button codes in retail:** (the codes above are Game Genie patches, not button codes) all 97 reads of the pads (`$A06C`–`$A079`) in the code were reviewed. They are Start to
  skip, menu movement, pause and the gun trigger; no sequence or held-button check, no table compare.
- **Game states:** all 12 entries in the state table at `$1580` are reachable. State 8 (`$118EE`) is the rank screen,
  ending, cast roll and staff credits. Its one dead setter at `$37E6` doesn't matter, since state 7 steps into it at
  `$18C6`.
- **Ending:** the staff credits (`$12653`) include nicknames (MOAI SASAKI, DEVI KOBAYASHI, COMO SOEDA, IKEJIRI
  OOUCHI, OTSUMAMI MATSUO). The 23-actor cast roll (`$121BC`, names in lowercase ASCII at `$12426`) is also
  part of the normal ending. Both are shown, not hidden.
- **Version differences:** besides the beta's extra strings, Japan and Europe say "MEGA DRIVE STAFF" for
  "GENESIS STAFF". No other text differs.

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. 33 runs of the USA cartridge: five from power-on, and 28 of 75 seconds that start at every stage and sections 0–3
(stage `$FFA170`, section `$FFA172`, lives held at 5). Together they ran 9,117 distinct instructions.

Everything sizeable that never ran belongs to the normal flow that random play doesn't reach: states 1, 8, 9 and 11 of
the state table at `$157E`, among them the rank screen and ending (state 8, `$118EE`, plus the object code at
`$7390`–`$8338` that its data at `$1174E` points to), and the high-score table drawing at `$3330`. Nothing unexplained
is left over, so the coverage agrees with the review above.

## Text format

`0x00` space, `0x02`–`0x14` digits 0–9, `0x16`–`0x48` A–Z (step 2), `0xFF` end; each string is preceded by a VRAM
word. `python tools/letext.py <rom>` lists every string.
