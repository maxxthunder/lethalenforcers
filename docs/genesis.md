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

## Game Genie codes ✓

Each one was entered from power-on in BizHawk with the master code, and checked against a control run. The USA codes
for player 1 overlap [GameHacking.org](https://gamehacking.org/game/15386)'s list: its master code and "infinite
lives" are the same codes, and its infinite credits (ABAT-BE46) and ammo (GBCT-AA5J) patch the same routines. That
list has no Europe codes and no Game Genie codes for player 2, so those are ★ new.

| Effect | USA, Japan | Europe ★ | Change |
|--------|-----------|--------|--------|
| **Master code** (needed for all of these) | CTBT-AA6E (known) | CTBT-AA6E | `$384`: skip the ROM checksum |
| **NO DAMAGE**, player 1 | ABBT-BA8T (known) | ABCA-BA2E | `$43D0` (EU `$4404`): life loss subtracts 0 |
| NO DAMAGE, player 2 | ★ ABCA-BA7G | ABCA-BA84 | `$44A6` (EU `$44DA`) |
| **Infinite credits** | JBAT-AYW8 | JBAT-AYYW | `$415E` (EU `$4192`): the continue no longer takes a credit |
| **Infinite ammo**, player 1 | SBCT-AYXJ | SBCT-AYY6 | `$4568` (EU `$459C`): a shot no longer uses a bullet |
| Infinite ammo, player 2 | ★ SBDA-AYV6 | SBDA-AYXT | `$463C` (EU `$4670`) |

NO DAMAGE does on the retail cartridges what the beta's hidden menu toggle did: the beta skips the same subtraction
(`$4450`) when `$A156` is set. Pro Action Replay codes for lives, credits, ammo, stage and section are on GameHacking.org
too (`FFA09E`, `FFA094`, `FFA0AE`, `FFA171`, `FFA173`). In the tests, lives (`$A09F`) stayed at 5 for the whole run while the control run
died, a continue left credits (`$A094`) at 5 where the control dropped to 4, and ammo (`$A0AE`) stayed at 6 while
firing. The Europe codes (the same code, `$34` later) were run the same way and gave the same results. Test:
[`tools/tests/genesis_codes.lua`](../tools/tests/genesis_codes.lua) (`EU=true` for Europe).

## Start on any stage and section (Game Genie) ✓

Pressing Start on the title runs `move.w #1,$A170; clr.w $A172` (`$2C26`, Europe `$2C5A`): stage 1, section 0. The
stage codes, which change the 1, are already on GameHacking.org (by Tony Hedstrom, USA only), along with a "view the
ending" code that changes the state number after it (`$2C32`). ★ New: the section codes turn the `clr` into
`addq.w #section`, which works because power-on and game over both leave the section at 0, and all the Europe codes.
With the master code that's three codes, with no trip to the Options screen.

| Effect | USA, Japan | Europe ★ |
|--------|-----------|--------|
| Start on stage 1 / 2 / 3 / 4 / 5 | AE0A-AABJ / AJ0A-AABJ / AN0A-AABJ / AT0A-AABJ / AY0A-AABJ (known) | AE0A-AAC6 / AJ0A-AAC6 / AN0A-AAC6 / AT0A-AAC6 / AY0A-AAC6 |
| ★ Start on section 1 / 2 / 3 / 4 (counting from 0) | SA0A-BEVN / SA0A-BJVN / SA0A-BNVN / SA0A-BTVN | SA0A-BEXA / SA0A-BJXA / SA0A-BNXA / SA0A-BTXA |

Stages 1, 2 and 4 have sections 0–3, stage 3 has 0–4 (4 is the Shooting Range) and stage 5 has 0–2; the script table
(`$EA1A`) repeats the last section to fill five slots. Tested from power-on in BizHawk: 1-0, 2-3, 4-1, 5-2 and 3-4 on
the USA cartridge and 2-1 and 5-2 on the Europe one, with a game over and an attract demo in between in one run. The
section code adds to whatever the Options screen's section row (known codes above) was set to. Test:
[`tools/tests/genesis_start_stage.lua`](../tools/tests/genesis_start_stage.lua).

![Starting on 2-3, 4-1, 5-2 and 3-4](images/genesis_start_stage.png)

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
  sections. See the command-by-command comparison below.

## Sega CD vs Genesis, command by command ○

Every section's script was paired with its disc version and diffed by command, and every enemy wave table was
compared record by record. Enemies aren't placed by the scripts: command 2 loads a wave from a table (cartridge
`$9868`; on the disc, inside each section's DATA file at `$28004`), so the tables matter more than the scripts.
Disc addresses are `SUBCODE.BIN` file offsets (it loads at `$1C800`).

**No enemy, item or event is added or removed.** All 65 waves pair up with the same number of enemies. What changes:

- **Sound and loading.** Two corrections to what this page said before:
  - Command 4 (`0004 000A n 0002 8000`) doesn't play CD audio. It loads disc file n (in directory order, 0 = DATA01,
    1 = DATA11 …) to `$28000`.
  - CD music is command 5, which the cartridge replaces with FM music (`0005 0006 008F`, cartridge `$EABA`).
  - `$43` and `$5A` aren't wait lengths. They're sound IDs: command `$24` calls the sound driver on both, and the
    disc renumbers the sounds (`$43`→`$5A`/`$5B`, `$44`→`$5D`/`$5E`, `$49`→`$77`). For example, cartridge `$EAD8`
    `0024 0006 0043` pairs with disc `$321A` `0024 0006 005A`.
- **Disc-only commands** (the cartridge leaves these empty; disc jump table at file `$2078`):

  | Command | What it does |
  |---------|--------------|
  | `$16` | Stops the CD |
  | `$17` | Fades the CD |
  | `$18` | Probably waits for a jingle to end |
  | `$1E` | Sets `$180F2`; attract loop only |
- **Waits:** section-end waits double on the disc (command `$12`, `$80` → `$100`, 16 times), which probably
  covers the CD seek.
- **Enemy renumbering:** types `$DD`→`$8E` (4-1) and `$DB`/`$DC`→`$AB`/`$AC` (5-1). These are one for one, so probably
  only the numbering changed for the DATA files.
- **Entry points:** some enemies enter from a different x on the disc, and three delays are shorter. The cases are
  1-2 (x -`$20` → 8), 4-0 and 5-0 (x -`$10` → `$20`; delays `$70`→`$40`, `$40`→`$10`, `$48`→`$18`).
- **Order:** in 4-1 and 5-2 the disc starts a wave before a RAM write, where the cartridge does it the other way
  round. The cartridge also has one extra write into the wave buffer in 5-2 (`$F6C6`), probably harmless, and a 5-2
  object sits at x `$C8` instead of `$E0`.

The stage 5-3 change in [segacd.md](segacd.md) doesn't show up here: it's in DATA53's per-object scripts, not the
stage scripts.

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
