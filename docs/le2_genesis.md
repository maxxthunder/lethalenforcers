# Lethal Enforcers II: Gun Fighters (Genesis): secrets report

ROMs checked: USA and Europe (they differ in 75,088 bytes: PAL timing and the header). Text is plain ASCII. Method:
68000 disassembly, string dump, and BizHawk runs.

✓ entered in an emulator · ○ read from the game's data, not entered

## Stage and section select (Game Genie) ✓

Game start (`$3CAE`) sets stage 1 (`$B18A`) and section 0 (`$B18C`). These codes change both; they work on the USA
and Europe cartridges (same addresses). Like LE1, the cartridge checks its ROM sum at boot (`$382`) and turns the
screen red on a mismatch, so a master code is needed. The master code and the stage codes are already on
[GameHacking.org](https://gamehacking.org/game/15390) (by Mezmorize and Tony Hedstrom, USA only), with one-code
section codes (SA8A-BEZY …, an `addq` on `$B18C`). ★ New: the three-code section select below, which also works after
the attract demo, and the confirmation that all of them work on the Europe cartridge.

| Code | Effect |
|------|--------|
| **CTBT-AA6G** | Master code: skip the ROM checksum (`$386`: `beq` → `bra`) |
| AE8A-AAFT / AJ8A-AAFT / AN8A-AAFT / AT8A-AAFT / AY8A-AAFT | Start on stage 1 / 2 / 3 / 4 / 5 (`$3CB0`) |
| M28A-BDP0 + VT8A-BDP6 + one of AA8A-AAF4 … A68A-AAF4 | Start on section 0 … 7 (AE8A-AAF4 = 1, AJ8A-AAF4 = 2, AN8A-AAF4 = 3, AT8A-AAF4 = 4, AY8A-AAF4 = 5, A28A-AAF4 = 6) |

The section codes turn `clr.w $B18C; move.w #0,$B15E` into `clr.w $B15E; move.w #section,$B18C`. All five codes fit
the Game Genie's five slots. Stages have 5, 4, 8, 3 and 6 sections (0-based). Tested from power-on in BizHawk:
stages 2–5, and stage/section 3-7, 5-5, 1-4, 2-3 and 4-2, including starting after the attract demo has run (the
demo leaves its own section behind, which the one-code `addq` version picks up), and 3-5 on the Europe
cartridge. Test:
[`tools/tests/le2_genesis_stage_select.lua`](../tools/tests/le2_genesis_stage_select.lua).

![Stage 3 section 7, stage 5 section 5, stage 1 section 4, stage 2 section 3](images/le2md_stage_select.png)

## No damage, infinite credits, infinite ammo (Game Genie) ✓

Same addresses on the USA and Europe cartridges; each needs the master code CTBT-AA6G. GameHacking.org already has
Game Genie codes for no damage (AJHA-AA92, a branch over the same `sbcd`) and ammo (REGA-A61T, the same instruction),
and Pro Action Replay codes for lives, credits, ammo, stage and section (`FFB0AE`, `FFB0A4`, `FFB0BE`, `FFB18A`,
`FFB18C`). ★ New: the infinite credits Game Genie code, and the Europe confirmation.

| Code | Effect | Change |
|------|--------|--------|
| **JAHA-AY10** | No damage: getting shot costs no life (both players) | `$EF6`: the life loss (`sbcd`) becomes `tst.w` |
| **★ JAET-AY12** | Infinite credits: joining or continuing doesn't take a credit | `$9F8`: same, in the credit routine `$9EE` |
| **LJGA-AY1T** | Infinite ammo (both players) | `$CF0`: `subq.w #1,(a2)` → `tst.w (a2)` |

Lives are `$B0AE`/`$B0B0` (shown as stars, 5 at the start; `$80xx` is the continue countdown, `$FFFF` out), credits
are BCD at `$B0A5`, and ammo is `$B0BE`/`$B0C0`. The life and credit loops subtract with `sbcd` without clearing X
first, so the codes replace the subtraction rather than the 1. Tested against control runs: lives stayed at 5
(control: 5 → 1 → continue countdown), credits stayed at 10 (control: 9 → 5), ammo stayed at 6 while firing (control:
6 → 0, in MAME, since BizHawk's port-2 Justifier puts the menu in gun mode). No damage and credits were also run on the
Europe cartridge, with the same result. Tests:
[`tools/tests/le2_genesis_codes.lua`](../tools/tests/le2_genesis_codes.lua),
[`tools/tests/le2_genesis_ammo.lua`](../tools/tests/le2_genesis_ammo.lua).

## ★ New: "wait for A+B+C" script command ✓

Each stage runs an event script. The interpreter (`$1F2A`) reads it per stage (`$B18A`, 1–5) and section (`$B18C`)
from `$A1F4`, and dispatches on each command word through a jump table at `$1F5A`. The handler just before that
table, at `$1F56` → `$2012`, is:

```
$2012  CMPI.B #$70,$B062   ; pad 1 holding A+B+C?
       BNE    return
       JMP    $1FE6        ; advance to the next event
```

Commands are `[command][length][arguments]`, and the dispatch scales the command word as a signed number, so
**command `$FFFF` reaches it**. Returning without advancing means the same command runs again next frame, so it's a
developer breakpoint: the script stops there until A+B+C is held. No script uses `$FFFF`, and nothing else
references `$2012`.

Made live by writing `$FFFF` over stage 1-1's sound command at `$A666` (Game Genie **98XA-B95G** with the master
code; Europe `$A66E`, **98XA-B95R**): the script stayed at that command for 20 seconds, and holding A+B+C moved it on
(position `$B152` `$40` → `$6E`). The control run went straight past. The Europe code behaved the same (✓). Test:
[`tools/tests/le2_genesis_wait_abc.lua`](../tools/tests/le2_genesis_wait_abc.lua).

## ★ New: view the ending (Game Genie), and the ending reached ✓

The ending is script command `$0E` (`$251E`), which runs the credits roller at `$9A74` (staff, cast, special thanks,
then COPYRIGHT 1994 KONAMI over a revolver and bullets). Only the last section of stage 5 uses it, after command 2
("wait until the boss is dead") and the results screen (`$0D`).

- **View the ending:** with the master code CTBT-AA6G, **B4XA-AADG** (Europe **B4XA-AADR**) writes `$0E` over stage
  1-1's sound command (`$A666`, the slot the "wait" code uses), so pressing Start goes straight into the ending
  (about two minutes). Stage 1-1 then carries on behind it with its scenery garbled, since the credits cleared video
  memory. ✓ USA and Europe; GameHacking.org has no ending code for this game.
- **The real thing:** starting on 5-5 with command 2 turned into an empty command, the section ran out by itself:
  results, the ending, then **stage 1 again**, with lives and score kept. The game loops rather than ending.
- **High-score name entry** (`$155EC`): with P1's score (`$B0A6`) set to 123,450, losing every life went to a
  letter grid for each player, which times out after about a minute. The table at `$D64C` holds 8 scores, 1,000 to
  300 by default. Nothing unexpected on either screen.

![The ending's first and last credits, and the name entry](images/le2md_ending.png)

Test: [`tools/tests/le2_genesis_ending.lua`](../tools/tests/le2_genesis_ending.lua).

## Event scripts ○

- **Everything is referenced.** Parsing every section's script from `$A1F4` (stages 1–5, plus stage 0 at `$A210`,
  the attract story, which visits scenes of stages 1–4) and every data block the commands point at covers the whole
  script area (`$A210`–`$BB4B`); no script or block is left over.
- **Commands 4, 5, `$15` and `$1A` are empty** (they just advance). No cartridge script uses them, but the Sega CD's
  scripts use them 37, 17, 10 and 12 times, with arguments: the cartridge keeps the disc's command numbering and
  blanks the commands it has no use for.

## Sega CD vs Genesis scripts ○

The Sega CD (`SUBCODE.BIN`, `$F6CC`–`$11458`) has the same stages with the same number of sections (5, 4, 8, 3, 6).
Every section was diffed command by command against its disc script, and every enemy wave table record by record.
Disc addresses are `SUBCODE.BIN` file offsets (it loads at `$BA00`).

Enemies come from wave tables, not script commands: command 2 loads wave n (cartridge table `$F778`; on the disc,
inside each section's DATA file), and `$14`, `$1B` and `$1C` load waves too. `$16` isn't a spawn, as this page said
before: it's the music fade (sound `$F7` on the cartridge, a CD fade on the disc).

**Disc-only commands** (disc jump table at file `$3F4C`; the four the cartridge leaves empty are here):

| Command | Disc uses | What it does |
|---------|-----------|--------------|
| 4 | 37 | Loads a DATA or BONUS file to `$20000`, or a PCM bank to `$50000` |
| 5 | 17 | Stops the CD |
| 6 | 29 | Plays a CD track (on the cartridge, FM music: IDs `$9B`–`$A4`) |
| `$15` | 10 | Swaps `$50000` with Word RAM `$98000`, around PCM loads |
| `$1A` | 12 | Stashes or restores `$20000` in Word RAM, so a section can use two DATA files |
| `$18` | 14 | Sound effect (once on the cartridge) |

**Content differences:**

- **★ 5-5: a post-boss scene the cartridge dropped.**
  - **On the disc,** after the boss the script shows graphics set `$14`, waits, plays sound `$EB`, shows set `$15`,
    then plays a jingle (disc `$1141C`–`$11438`).
  - **On the cartridge,** sets `$14`, `$15` and `$16` all point at the same list (`$C2AC`–`$C2B4` = `$0000C5A0`).
    The code at `$2080` still special-cases set `$15`, giving it an animation delay. So the scene was probably cut,
    and the leftover code shows it was planned.
- **★ 2-0: an extra wave on the disc.** The disc runs `0002 0006 0003` (disc `$102B6`): DATA21's wave 3, five
  enemies. The cartridge's table for that section (`$17FA2`) has only two waves. Most of 2-0's delays are also
  shorter on the disc (`$40` → `$10`), and two records change type (`$87` → `$7F`).
- **Enemies only on the cartridge:**
  - 1-4: type `$41` (`$17E70`).
  - 3-0: type `$8E` (`$18450`).
  - 5-3: two of type `$10F` (`$1A918`, `$1A9CA`).
- **Enemies only on the disc:** two of type `$CC` in 5-1.
- **Other changes:**
  - 3-0 gains scene object `$15F`.
  - 5-1's three `$12C` objects become `$160`/`$161` (cartridge `$B8FA`, disc `$1117C`).
  - 5-3's delays are almost all shorter.
  - Two enemies change type: `$2D`→`$15C` and `$4B`→`$15D`.
- **One cartridge-only flag:** in 1-0 and 4-0 the cartridge briefly sets `$B1FA`, which makes the enemy code at
  `$36F2` use a fixed animation instead of a random one. The disc never sets its copy.
- **Waits:** the waits after a fade are 2.7–3.2 times longer on the disc, probably to cover the CD seek.
- **Unused:** the disc's BONUS files hold a wave 2 (type `$15E`) that nothing loads. ○

Type numbers weren't matched to characters, so whether a type change turns, say, a civilian into an outlaw is
open. No disc section is missing from the cartridge or the other way round.

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. Two 240-second runs from power-on (6,251 distinct instructions), then 26 runs of 75 seconds, one per stage and section, started with
the stage and section select codes above written into the cartridge ROM (lives weren't held, since the lives address
above was found afterwards; random Start presses keep continuing in the same section). Together they ran **9,875** distinct instructions.

What never ran, largest first, is the normal flow random play doesn't reach:

- `$9B98` and `$9C84` (about 8 KB with what follows), just before the staff credits text (`$9D39`): the ending, now
  run (above).
- `$155C8`: high-score name entry, reached when a score beats the 8-entry table at `$D64C` (now run, above).
- `$15786` and `$159A0`: the results screen (scores at `$BA10`, `$B19E`).
- `$16808`: the end of the attract demo's recorded input (`$B20C`).
- Object code (`$601A`, `$742E`, `$8250`, `$8434`) that later scenes use. The largest of it (`$7030`–`$9000`) starts with
  the PAL lockout ([regions.md](regions.md)).

Nothing in it was found to be hidden.

## Checked and found nothing

- **The Sega CD level-select code** (Up Up Down Down Left Right Left Right A B C at the title) does nothing here
  (✓). No byte or word table holds that sequence.
- **Button codes:** the only held-button check in the code is the dead one above. Every other pad read is
  menu or gameplay input.
- **Difficulty:** "SUPER HARD" is a normal fourth setting (`$D62C` wraps 0–3).
- **Title menu:** "2PLAYERS JOYPAD1 & JOYPAD2" shows when a 3-button pad is in port 2 (✓ MAME, whose default is two
  pads). The menu (`$16DC4`) picks one of three lists by the device ID read from port 2 (`$B067`): a gun, a 3-button
  pad, or anything else. BizHawk's port-2 default isn't a 3-button pad, which is why it didn't show there.

  ![The title menu with a pad in port 2](images/le2md_menu_two_pads.png)
- **No Japanese text or font**, though the US cart is set up for Japanese consoles ([regions.md](regions.md)). The
  console's region is read only by the ™ check (`$6E9C`) and the region lock (`$7030`); what look like Shift-JIS
  runs in a byte search are sprite tile numbers and compressed graphics.
- **Credits** (`$9D39`) use nicknames, like LE1: M. MITCH UENO, N. NOREO TAKEMOTO, K. PACO SOEDA, A. AL FUJIO,
  M. GAINSBOURG OUCHI, H. DEVI KOBAYASHI. They also have a CAST list, and SPECIAL THANKS including Old Tucson
  Studios.
