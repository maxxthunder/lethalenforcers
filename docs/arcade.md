# Lethal Enforcers (arcade): secrets report

Sets checked: all nine MAME revisions in `lethalen.zip`. The main CPU is an HD6309 with a 256 KB program ROM
(`*01.u4`). Bank 0 holds the boot code and the test menu, bank 27 (file `$36000`) the other service screens; each
maps at CPU `$0000`–`$1FFF`, and the last 32 KB (file `$38000`) is fixed at `$8000`. Method: string extraction and a
string diff across revisions, 6309 disassembly ([`tools/dis6309.py`](../tools/dis6309.py), capstone), and MAME
runs (`D:/repos/nbajam/tools/emu/mame.py`).

✓ entered in an emulator · ○ read from the game's data, not entered

## Build dates: all nine, shown at power-on ✓

Every revision has its own build date at `$3FD03`, and MAME's set names
already give them all:

| MAME set | Version | Build date |
|----------|---------|-----------|
| lethalenux | unknown, US | 08/06/92 15:11 |
| lethalenua | UAA | 08/17/92 21:38 |
| lethalenub | UAB | 09/01/92 11:12 |
| lethaleneaa | EAA | 09/09/92 09:44 |
| lethaleneab | EAB | 10/14/92 19:53 |
| lethalenead | EAD | 11/11/92 10:52 |
| lethalen | UAE | 11/19/92 15:04 |
| lethaleneae | EAE | 11/19/92 16:24 |
| lethalenj | JAD | 12/04/92 17:16 |

The date isn't hidden. Hold **Test** while powering on: the EEPROM check screen (`$0430`, `LDU #$FD00`) prints it
on the bottom line.

![EEPROM check with the build date](images/arcade_eeprom_date.png)

Test: [`tools/tests/arcade_boot_date.lua`](../tools/tests/arcade_boot_date.lua). MAME draws this game upside down,
so the image is flipped to read.

## lethalenux: GUN CALIBRATION instead of GUN CHECK ✓

The earliest set, which MAME marks "hacked/proto?", has a different second test-menu item: **GUN CALIBRATION**
("AIM THE WHITE BOX WITH P1 GUN", "CALIBRATION COMPLETE", "NOW SAVING CALIBRATION DATA"). Every later revision
replaces it with GUN CHECK ("GUN AND MONITOR CHECK", "SHOOT ALL BOXES WITH P1 GUN", with help text). Saved
calibration fits an early build, before the game moved to checking the gun live.

![lethalenux test menu](images/arcade_ux_menu.png)

![GUN CALIBRATION screen](images/arcade_ux_gun_calibration.png)

## ★ New: uncalled developer stats page (lethalenux, lethalenua) ✓

The two earliest US sets have service screens nothing calls. Bank 27 starts with a table of service-screen
entries, reached only through small stubs that select bank 27 and `JSR [$00nn]`. Listing every such stub in every
revision:

| Set | Entries | Never called |
|-----|---------|--------------|
| lethalenux (08/06/92) | 11 | `$06` → `$1353` stats page, `$0A` → `$1582` (not code), `$0E` → `$19F1` palette step test |
| lethalenua (08/17/92) | 13 | `$06` → `$1784`, `$08` → `$16DC` stats page, `$0A` → `$19B3` (not code), `$0E` → `$1E22` palette step test |
| UAB (09/01/92) and later | 9–10 | none |

**The stats page** (`$37523` in lethalenux) has terse labels: **T T, T P, T CNT, T C, A P T, A C, T/T** in one
column, **T 1, T 2, T 12, RST** (shown as hex, with an H suffix) in another, and a 5×4 grid of `0000 00` counters
below. It reads the same 3-byte audit counters as GAME AUDITS (`$3493`, `$3496`, `$349D`), plus counters the
finished audits never show (`$3988`–`$398F`, `$3915`). That points to an early developer version of the audits:
maybe totals for time, plays, continues and credits, averages, per-player time, and a per-stage table. These
meanings are guesses from the labels. RST counts up while the page is open.

Getting it on screen: point the GAME AUDITS entry (`$02`) at `$1353` and pick GAME AUDITS. The page then draws,
but its first instruction (`JSR [$801A]`, clear screen) wipes it every other frame, so the screen looks black.
Tilemap dumps caught it between clears. With that call replaced by NOPs it stays up:

![Stats page](images/arcade_ux_stats_panel.png)

*Fresh EEPROM, so the counters are zero.*

lethalenua's copy is entry `$06` → `$1784`. Pointing its GAME AUDITS entry (`$36002`) there and NOPing the clear
call at `$37784` shows the same page, but the patch must go in after the power-on ROM check, which would otherwise
fail on U4:

![lethalenua stats page](images/arcade_ua_stats_panel.png)

Test:
[`tools/tests/arcade_ux_stats_panel.lua`](../tools/tests/arcade_ux_stats_panel.lua).

**The palette step test** (`$19F1` in lethalenux) cycles one palette entry (`$47FE`) through 32 levels and prints
the step number in hex. Read from the code only.

A dead end, noted so nobody repeats it: `$397E`, which some of this code tests, is DIP switch 1 (Sound Output),
not a debug flag.

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. Two 240-second runs of `lethalen` (coins, start, guns aimed and fired at random) ran 5,682 distinct instructions,
4,906 of them in the fixed bank (`$8000`–`$FFFF`). The trace gives CPU addresses without the bank number, so code in
the `$0000`–`$1FFF` window can't be told apart by bank. In the fixed bank, almost all of `$D000`–`$FFFF` never ran,
but it's data (the coin text at `$E32C`, tables, the build date at `$FD03`). Nothing new.

## Checked and found nothing

- **Test menu:** every item in the final version (I/O, GUN, SCREEN, COLOR, SOUND, MASK ROM, GAME OPTIONS,
  COIN OPTIONS, AUDITS, GAME MODE) is reachable. "SOUND SCALE CHECK" is a normal row of the sound check.
- **Region text:** the strings differ only in legal notices (North America, Asia, Japan), coin and life text, and
  the Spanish words for the language DIP switch (TIEMPO, CUALIFICAR, ASALTO).

## Not done

- **Unused graphics** are in [graphics.md](graphics.md#arcade): a crouching gunman, a ski-masked robber's firing
  frames and a 77-tile character with no frames. Background tiles: see [graphics.md](graphics.md#background-tiles-); random play doesn't get past the
  first stage, so unused ones weren't found.
- **Button codes:** the cabinet has only Start and trigger per player, and in-game text is tile-coded (not
  decoded), so I didn't hunt for in-game codes.
