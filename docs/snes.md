# Lethal Enforcers (Super Nintendo): secrets report

ROMs checked: USA, Europe and Japan. All three hold the codes below at the same addresses (`$81C376`–`$81C3D3`).
Method: 65816 disassembly (a copy of `D:/repos/nbajam/tools/disasm.py` run with blank label files), a search of
the whole ROM for every mode change and button table, and Mesen 2 runs (`D:/repos/nbajam/tools/emu/mesen.py`).
Addresses are for the USA ROM.

✓ entered in an emulator · ○ read from the game's data, not entered

## The three button codes

The game keeps one table of three button sequences, each ending in `$0000`, at `$81C376`. A checker at `$82A089`
compares them with a buffer of buttons pressed (`$7E4490`, count `$1D24`). The match must be exact from the first
press, so a stray button means starting over.

| # | Where | Buttons | Effect | Status |
|---|-------|---------|--------|--------|
| 1 | Pause, checked on unpause | Up Up Up, Down Down Down, Left Right Left Right Left Right, B A B A B A B A | Credits (`$1FF6`) back to 8 | ✓ known (GameFAQs) |
| 2 | Pause, checked on unpause | A Y A Y, L R L R (shoulder buttons), X, B B B B | Toggles `$1B26`: civilian shots stop costing lives | ✓ ★ New |
| 3 | Stage Select screen | Up, B B B, A, B B B, A, Right, Left | Section select | ✓ ★ New |

GameFAQs lists code 1 as "Left, Right (3x), B, A (4x)". The table shows it's Left-Right three times and B-A four
times.

![Code 1: credits forced to 3, then 8 after the code is entered on the pause screen](images/snes_credits_code.png)

### Code 2: no penalty for shooting civilians ✓

- Entered while paused; it takes effect when you unpause. Enter it again to undo. `$1B26` is 1 in normal play and
  the code flips it to 0 (test: 1 → 0, credits untouched).
- `$1B26` is read at `$8485C7`. When a shot object of type `$28` or higher (civilians) is killed with the flag set,
  the game sets `$1DC4` for that player and plays sound `$10`. With the flag clear, it does neither. Two more reads,
  at `$848736` and `$84AAD4`, guard similar paths; I didn't trace them.
- `$1DC4` is the penalty. Forcing it in play cost a life (`$B2` 2 → 1) and added one to the civilian-hit count
  (`$1DA8` 0 → 1), through `$8298C7`.
- Not entered: actually shooting a civilian with the code on. The flag toggle was tested; the effect comes from
  reading the code plus the forced-penalty run.

### Code 3: section select ✓

On the STAGE SELECT screen (mode 6, `$72` = 3), every new button press is recorded until the code matches
(`$82BBA1`). B fires a shot, so **hold Up first**: that moves the pad crosshair above the mission panels, and the
B presses then miss harmlessly. Then:

- `$1CA6` = 1. Any shot into the strip above the panels (Y < `$3C`) at X 0–63 sets the section to X ÷ 16,
  so 0–3 from left to right (`$82BB88` → `$A2` and `$1F08`).
- Then shoot a mission. It starts at that section instead of the beginning.

![Mission 1: no code, section 0, section 2, section 3](images/snes_section_select.png)

*Mission 1 starting normally, then at sections 0, 2 and 3.*

Test: [`tools/tests/snes_section_select.lua`](../tools/tests/snes_section_select.lua). The two shots are
simulated by writing gun 1's position and trigger (`$049A`, `$049E`, `$04B6`) just before `$82BB3F` reads them,
since a pad doesn't move the gun crosshair.

## Debug modes: three, two known

The game's mode is `$42`, and the table at `$8084C3` holds 18 entries. A ROM-wide search for every mode change (the
setters at `$808690`/`$80869B`, and `INC $42`) found nothing that ever selects modes **2, 7, 10, 15, 16 or 17**.
Modes 10 and 15 are empty (`RTL`). The rest are reached by changing the mode that GAME START on the Option Mode
menu sets: `LDA #$0004` at `$8089D4`.

| Mode | Screen | Game Genie | Status |
|------|--------|-----------|--------|
| 7 | Konami Gun System Check Mode | D562-1F04 | ✓ known |
| 16 | Sound Check Mode (RG024) | FD62-1F04 | ✓ known |
| 17 | "OBJ" / "BG1" test screen | **FF62-1F04** | ✓ ★ New |

Mode 17 (`$82A5DC`) shows "OBJ", a cyan and magenta block, and a crosshair the d-pad moves. Select switches the
label to "BG1". It looks like a test of the gun against a sprite and a background layer; I didn't trace exactly
what it measures.

![Mode 17](images/snes_mode17_obj.png) ![Mode 17 after Select](images/snes_mode17_bg1.png)

## ★ New: the known Game Genie codes for Europe and Japan ✓

[GameHacking.org](https://gamehacking.org/game/43562) lists USA codes only. Matching the code around each patched byte
finds the same instruction in the other two ROMs: the Europe ROM has most of them at the same address, and Japan's are
`$0A` later in bank `$82`.

| Code (USA) | Effect | Europe | Japan |
|------------|--------|--------|-------|
| 3CB5-140C | No damage from bad guys (`$829979`, DEC of lives `$B2` → NOP) | 3CB5-140C ✓ | 3CB6-1DAC ✓ |
| 3CCE-C4AB | Infinite bullets (`$82A6FB`, DEC of `$1FC0` → NOP) | 3CCE-C4AB ✓ | 3CCD-3F0B ✓ |
| 6DC2-CF24 | Invincible (`$84AAD7`; Europe and Japan `$84AADF`) | 6DC2-C724 ✓ | 6DC2-C724 ✓ |
| 6DBF-1FAC | Keep weapon until you die (`$829917`, BEQ → BRA past the store to `$1FBC`) | 6DBF-1FAC ✓ | 6DB4-1D0C ✓ |
| 3CB2-446C | No life lost for hitting civilians (`$8298DA`) | 3CB2-446C ○ | 3CB3-4FDC ○ |

No damage was run in Mesen on both ROMs: lives stayed at 5 for a minute of enemy fire, where the control runs went
from 5 to 0.

The other three were checked by firing with the pad. The simulated gun shot used elsewhere sets the trigger latch
(bit 0 of `$4B6`) itself, and the routine that takes a bullet (`$82A6DE`) returns early when that bit is already set.
So those shots never cost a bullet. Pad B (bit `$8000` of `$1DA2`, read at `$829A04`) goes through that routine. In
20 seconds of the first mission on each ROM, against a control run:

- **Bullets:** stayed at 6, while the patched instruction ran about 48 times. Control: 6 → 0.
- **Keep weapon:** a weapon put in `$1FBC` survived three or four hits. Control: reset to 0 on the first hit.
- **Invincible:** lives stayed at 5. Control: 5 → 2.

The civilian code stays ○: no civilian was hit, so its instruction never ran. Test:
[`tools/tests/snes_codes_gun.lua`](../tools/tests/snes_codes_gun.lua). USA's "infinite continue" (C2A3-17A8) only changes the credits set when a game starts
(`$82CDEF`), so it wasn't ported. A mission select needs no code: the Stage Select screen already offers every
mission. Test: [`tools/tests/snes_codes_regions.lua`](../tools/tests/snes_codes_regions.lua).

## Text ✓

Text uses a hex-digit-first table: `0`–`9` = `$40`–`$49`, `A`–`F` = `$4A`–`$4F`, `G`–`Z` = `$60`–`$73`, `$00` space,
`$FE` new line. Large two-row text uses tiles `$6x` (top) and `$7x` (bottom).
[`tools/snestext.py`](../tools/snestext.py) dumps every string (242 hits in the USA ROM). Besides menus, mission
briefings, the stage select, the reload hint ("SHOOT OFF SCREEN") and the credits (a SUPER NES staff list and the
arcade staff list), one string stands out:

- **"NIGHT VISION"** (`$81A251`, large font). It turned out to be normal gameplay. In the Chemical Plant
  (mission 5, section 2), a shootable object (`$84C39F`, 4 HP) fires event `$0C` when destroyed. The event table at
  `$82C53D` (entry 6 → `$82CA1C` → `$82AEFF`) then switches the scene to a green night-vision view and flashes the
  banner for `$170` frames. ✓

![NIGHT VISION in the Chemical Plant](images/snes_night_vision.png)

## ★ New: uncalled debug-key handler ✓

Chasing NIGHT VISION led to a routine at `$829E52` (USA and Europe; `$829E5C` in Japan) that nothing calls, by
`JSL`, `JSR`, `JML` or pointer. It's a set of developer button combos that fire stage events directly:

| Pad | Hold | Press | Effect |
|-----|------|-------|--------|
| 1 | Select | B | `$1EF6` = 1 (the routine's own mode switch) |
| 1 | Select | Y | `$1D5A` = 1 |
| 1 | Select | X | Event `$0C`: NIGHT VISION |
| 1 | Select | R | `$1B10` = 1 |
| 2 | Select | Y | Event `$0A` (with `$C4` = 2) |
| 2 | Select | Up / Down | Stage sequence `$1CC0` = 1 / 2 |
| 2 | Select | B | Event `$10` |
| 2 | Select | Left | `$C4` = 8 |

Events `$0A` and `$10` are the same ones the game fires itself elsewhere (`$848A7C`, `$80B955`).

**Made live in Mesen.** Redirecting gameplay's per-frame `JSL $8295A2` (at `$808606`) to a stub in free ROM
(`$80C8E0`) that also calls `$829E52` brings the keys to life:

| Combo | Seen |
|-------|------|
| Select + X | NIGHT VISION switches on immediately, even in the bank (with garbled graphics: that stage lacks its assets) |
| Select + R | **Section skip:** `$1B10` = 1, and the end-of-section ACCURACY tally appears |
| Select + Y | Starts the `$1D5A` event sequence; a gun pickup appears at the screen edge |
| Select + B | Opens page 1, a **large-sprite viewer**: shows "CAUTION!", B toggles to the LETHAL ENFORCERS logo, Select returns |

The first group reacts to either controller; the pad-2-only group (`$22`/`$26`: Select+Up and others) did nothing
in these runs.

![Select+X, Select+R, Select+Y, and page 1's two sprites](images/snes_debug_keys.png)

The routine has four pages, chosen by `$1EF6` (table `$9E8C`, `$9F0F`, `$9F7A`, `$A023`):
- **Page 0:** the combos above.
- **Page 1:** the sprite viewer (object `$0830`, images `$F76B`/`$F7AC`).
- **Page 2:** press X three times to create two markers, moved by pad 1's and pad 2's d-pads. Their positions go to
  `$1CCE`–`$1CD4`, the variables the NIGHT VISION sequence uses, so it's a positioning tool for that effect. Only
  reachable by setting `$1EF6` = 2; no visible result in the test.
- **Page 3:** calls `$82B4AC`, the boss energy gauge (a six-tile label plus a bar the length of `$1DC2`), which
  the game also draws from seven normal places. Nothing hidden.

Test: [`tools/tests/snes_debug_keys.lua`](../tools/tests/snes_debug_keys.lua).

## ★ New: Europe and Japan differences ○

Aligning each bank shows most of the 18,762 (Europe) and 42,709 (Japan) differing bytes are code that moved. The
real changes:

- **Europe and Japan add an uncalled debug routine** at `$80BB93`. When combined input `$38` has Select, it
  toggles `$1B26` (the civilian-penalty flag that code 2 toggles); when R is pressed, it redraws the pause panel
  (`$A20D`). Nothing calls it, by `JSL`, `JSR`, `JML` or pointer. The US ROM doesn't have it.
- **Japan** has Japanese menus (tilemaps in bank `$81` from `$DEB8`) and a Japanese font (bank `$82`).
- Bank `$85`'s pointer tables shift by 8 bytes in both, only because the code they point to moved.

## Code coverage ○

Eight 6,000-frame Mesen 2 runs of random pad input ([`tools/tests/snes_coverage.lua`](../tools/tests/snes_coverage.lua))
logged every instruction the CPU ran, with its register widths: 13,197 distinct instructions in ROM. Fed back into
the disassembler as entry points, they raise its traced code to 24,948 instructions (2.7% of the ROM, from about
1.6%), of which the runs executed **53%**. (Longer single runs crashed Mesen, so the runs restart from power-on and
mostly cover the menus, the first missions and attract mode.)

The largest traced pieces that never ran include two already known to be unreachable: the uncalled debug-key
handler (`$829E52`) and the button-code checker (`$82A09F`), which random presses never satisfy. The rest
(`$84B142`, `$82A8A3`, `$84C193`, `$809A67`, …) weren't identified; most are probably later missions and
endings the runs didn't reach.

**Second pass, every mission.** 24 more runs ([`tools/tests/snes_coverage_missions.lua`](../tools/tests/snes_coverage_missions.lua)),
one per stage-select panel (Training and missions 1–5) and starting section (0–3, through code 3). Each holds lives
(`$B2`) at 5, sets the section-skip flag `$1B10` about every 1,500 frames, and mixes random pad input with random
gun shots. Between them they reached every mission, the end-of-section tallies, GAME OVER and the option menu. All
runs together executed **23,871** distinct instructions in ROM (from 13,197). As entry points, they raise the
disassembler's traced code to 30,332 instructions (3.6% of the ROM); 69% of that ran.

What still never ran, largest first:

- *(Since reached in play, below.)* Two stage events no coverage run fired: the event table at `$82C53D` (the one
  NIGHT VISION uses) sends event `$0A` to `$82B115` and event `$12` to `$82C7F0`, about 1.3 KB together. Both drive
  the scene script runner `$82A1C8`. Event `$0A` is fired by the handler for object type `$21` (`$848A79`) and by
  the uncalled debug keys (pad 2, Select+Y); `$82C7F0` advances the stage sequence `$1CC0` that the debug keys'
  Select+Up/Down also set. They're ordinary scenery changes the runs never got far enough to see, not cut content.
- **Object handlers for kinds that never spawned**, through the bank `$85` pointer tables: `$84A41A` (1.3 KB, the
  largest), `$848E35`, `$84B6C8` and `$84C3EB`. Random shots rarely kill enough to trigger later spawns.
- The known unreachable code above (`$829E52`, `$82A09F`).

## Effect objects that never appeared ✓

The objects at `$0D00`–`$117F` (16 slots of `$48` bytes) are the effects spawned when something is shot. Their kind
(`$14`) picks a state table through `$8586B8`, and the largest never-run handler above, `$84A41A`, is kind 9's
first state. The spawner (`$84A94F`) picks the kind from the shot object's type (table `$858758`, kinds 1–4) or,
for a civilian (type `$28` or higher), kind 1 or 9 by bit 0 of `$38`. Just before the civilian call (`$848663`)
the game clears that bit, so **kind 9 is the normal effect for shooting a civilian**. The coverage runs simply never
hit one (`$8485C7`, the civilian-penalty check, never ran either).

Forcing each kind into the first effect spawned in a mission (patching the kind written at `$84A9AA`):

| Kind | Seen |
|------|------|
| 9 | A **"CAUTION!"** banner at the spot for 48 frames (image `$F9DA`), then gone. The civilian warning. |
| A, D | Deleted on their first frame. |
| B | Falls with gravity, can be shot (it counts `$1DF6` and plays sound `$14`), sound `$15` when it lands. Draws nothing in any mission. |
| C | Arcs toward a random point, sound `$32`. Draws nothing in any mission. |

![Kind 9: CAUTION! where the robber fell](images/snes_caution_effect.png)

No code writes kinds A–D: besides `$84A94F`, the only other spawner (`$84AA20`) is passed kinds 4, `$0E` and `$0F`.
Kinds B and C are thrown or dropped objects that were cut, and their image pointers no longer lead to graphics.

The other never-run handlers aren't whole objects: `$84B6C8` is state 2 of type `$10` in the enemy list,
`$848E35` is enemy type `$35`'s handler, and `$84C3EB` is a state past type `$27`.

### Events `$0A` and `$12`: where they are and what they show ✓

Enemies come from per-section wave lists in bank `$85`. The loader `$8499F7` follows `$859A7C[$A0]` to each
section's wave list and expands each 9-byte ROM record into a 32-byte record at `$7EF000` (`$849B8A`; the type goes
to +4 at `$849BEC`). An earlier probe found those records empty because it read `$7FF000` by mistake. When a wave runs
out, the game sets `$1D5A` (`$849587`) and loads the next, up to the last wave in `$8582A4`.

- **Type `$21` is placed once:** `$85D643` (`70 00 00 21 21 09 10 00 1F`), mission 5, section 2, in the last wave
  (wave 3). Its action 9 (picked through `$858094`) goes to `$848A29`, which counts `$1CC0` up and fires event `$0A`
  (`$848A79`). This corrects the note above: `$848A29` is action 9, not "state `$12`", and `$849180` is type
  `$21`'s action-F entry. Types `$1D`–`$20` end missions 1–4, so `$21` is probably mission 5's boss.
  - **✓ Fired in Mesen:** mission 5, section 2 from the Stage Select screen (code 3), with `$1D5A` set to move the
    waves on. `$848A79` ran as wave 3 began, and the event-`$0A` handler `$82B115` ran 10 frames later.
  - **★ What it shows ✓: the mission 5 boss's entrance.** Reached without forcing the waves (below), with the
    player still in, at frame 9150, in wave 3. After `$82B115` runs, a large patch of the factory scenery turns flat
    pale grey-white and an attack helicopter comes down into it, the boss. In the control run, with the event's `STA $C2`
    (`$848A7C`) removed, the scenery stays and no helicopter comes. The "broken scenery" of the forced run was this
    opening.
- **Event `$12`** is set in one place, `$848D58` (`LDA #$8012; STA $C2`), in type `$0D`'s action-F handler, on its
  first frame when the section (`$A2`) is 1. The only `$0D` placed in a section 1 is `$85B551`: mission 3, section 1,
  last wave (record 19 of 24). In a 9,000-frame run with fire aimed at live enemies, that wave started but the
  `$0D` never appeared, because about 20 of the wave's enemies have to go first.
  - **★ Fired in play ✓: the baggage cart's window opens.** With the assist below, type `$0D` appeared at frame
    5780 of mission 3, section 1 (lives still 5) and set event `$12` the same frame. `$82C7F0` runs the scene script
    at `$81D551` through `$82A1C8`, up to three steps a frame: 14 tile blocks (`$82C0B7`, tilemap words
    `$0594`–`$061C`) within about 20 frames, then `$1CC0` = 1. They open the side window of the red baggage cart, and the `$0D` gunman stands in
    it. In the control run (the event's `STA $C2` at `$848D5B` removed) the cart stays shut and no steps run.

**How the waves were moved on.** ○ From the loader (`$8494F6` on): a record in the expanded wave list (`$7EF000`,
32 bytes) waits until `$CC` reaches its +`$1E`, and `$849894` appears to hold it while an earlier record with the
same +`$1D` byte is still active (+0 negative). An active enemy record (type < `$28`) keeps the wave open; when none
is left, `$84956D` sets `$1B10` and, unless it's the section's last wave (`$8582A4` table), `$1D5A` for the next.
✓ Simulated shots don't kill (in 10,000 frames of either mission the first wave never ended), so the runs use a
logged assist: every 240 frames, active enemy records are marked done (+0 = 0). That moved the waves on in both
missions. Type `$21` is spared in mission 5, since marking its own record done kept the event from firing.
Invincible and infinite bullets were on.

![Event $12 (top: control, then event, at two moments) and event $0A (bottom, likewise)](images/snes_events_shown.png)

Placed types that never appeared in the spawn logs include `$35`, whose never-run handler `$848E35` is listed above
(`$85B24E`, mission 3, section 0, wave 2). Test: [`tools/tests/snes_events.lua`](../tools/tests/snes_events.lua).

## Not done

- **Disassembly coverage** is still low (3.6% of the ROM traced, most of the ROM being graphics), so other code
  may be unread. The button-table search covers the whole ROM, though.
