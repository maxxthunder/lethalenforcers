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

## Checked and found nothing

- **Button codes in retail:** all 97 reads of the pads (`$A06C`–`$A079`) in the code were reviewed. They are Start to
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
