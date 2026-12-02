# Lethal Enforcers II: Gun Fighters (arcade): secrets report

Sets checked: le2 (EAA, Asia), le2u (UAA, US) and le2j (JAA, Japan: *The Western*). The hardware is Konami GX: a
68EC020 with the game program at `$200000`. The program is four 128 KB ROMs, interleaved in the order 05/04/03/02
(`312?aa05.26b` is the high byte). Method: string extraction, 68020 disassembly
([`tools/dis020.py`](../tools/dis020.py)), and MAME runs (`D:/repos/nbajam/tools/emu/mame.py`). MAME also needs the
Konami GX BIOS (`konamigx.zip`, found under `K:\Games\Arcade\MAME 0.289 ROMs (bios-devices)`).

✓ entered in an emulator · ○ read from the game's data, not entered

## ★ New: three debug screens nothing can reach ✓

The main loop (`$201B56`) jumps on a mode byte at `$C00000` through a 7-entry table. Mode 0 is attract, 1 is
gameplay and 2 is test mode. Modes **3, 4 and 5→6** are complete developer tools. A search for every write to
`$C00000`, direct or through an address register, finds setters only for modes 1 (three places) and 2
(`$2019DA`), so the shipped game never enters the others. Writing the mode byte in MAME brings each one up:

| Mode | Handler | Screen |
|------|---------|--------|
| 3 | `$217BEA` | **Character viewer.** The full font and tile sheet (KONAMI logo included), a hex ruler and FLH / FLL / COL fields. |
| 4 | `$218AFA` | **Object editor.** Runs over a live stage with a table headed **KND ACT PTN FLP X Y ZM HUE** (kind, action, pattern, flip, X, Y, zoom, hue) and a cursor. |
| 5 → 6 | `$21A7A8`, `$21A7BA` | **Object viewer.** KIND / ACT / H ZOOM / V ZOOM, a cursor, and a TM/OS table. KIND steps through `$00`–`$42`: 67 object kinds, matching the list of 3-letter codes at `$22E24B` (NHT, MSK, HIT, ...). |

![Character viewer](images/le2arc_mode3_charviewer.png) ![Object editor](images/le2arc_mode4_objeditor.png)
![Object viewer](images/le2arc_mode6_objviewer.png)

They're driven from a joystick panel (`$D5C000`), which the game reads only when the debug flag below is set. With
the flag on, inputs change the values on screen ("MSK" in the editor, `>FF` in the character viewer). I haven't
mapped every control. Test: [`tools/tests/le2_arcade_debug_modes.lua`](../tools/tests/le2_arcade_debug_modes.lua)
(`MODE=3`, `4` or `5`).

## ★ New: debug flags in ROM ○ / ✓

Right after the `0123456789ABCDEF` table (`$2201EC`) sit build switches, all off in the retail ROMs:

| Flag (EAA/JAA) | UAA | Value | What it does |
|----------------|-----|-------|--------------|
| `$2201FC` | none | EAA 1, JAA 0 | Title: *Gun Fighters* (1) or *The Western* (0). See below. |
| `$2201FD` | `$2201F4` | 0 | **Debug mode.** See below. |
| `$2201FE` | `$2201F5` | 0 | Hides the "© 1994 KONAMI / ALL RIGHTS RESERVED" lines and the regional legal warning. |

With the debug flag set (✓ that the joystick panel is then read; the rest ○, from the code), it:

- reads the joystick panel every frame into `$C00C46`–`$C00C4B` (`$201A4E`);
- in attract or gameplay, makes panel bit 4 toggle a byte of `$C00B46` (`$201B08`): a pause (✓, below);
- in gameplay, makes panel bit 5 reset the stage's substate (`$20427E`);
- makes the boot RAM test skippable through a DIP switch (`$200C36`), and stops the game from hanging when the
  RAM/ROM check fails (`$201022`);
- freezes a countdown while `$D5A001` bit 6 is clear (`$202E44`; MAME doesn't expose that bit);
- ends the current section when `$D5A001` bit 5 is low and Service 1 is pressed (`$204102`; ✓, below);
- with Coin 1's bit (`$D5A001` bit 0) clear, uses the DIP switch high nibble (`$D5A000`) in place of a value
  compared in object selection (`$206DCA`);
- relaxes a check at `$203668`;
- in the object loop (`$2079D8`), prints the values at `$C012DE` and `$C0131E` (`$20681C`) when `$D5A001` bit 3 is
  low, and calls `$2068F4` when bit 1 is low. Not tried. ○

## Other notes

- **Two credit lists:** the polished "DEVELOPMENT STAFF" roll with full names and SPECIAL THANKS, and a rougher
  "LETHAL ENFORCERS 2 / DEVELOPMENT STUFF" [sic] list with short names and "ACTORS & ACTORESS" [sic]. Both are
  used by the ending, gameplay substate 10 (`$C00003`, table at `$20C7D8`, routine `$20E76C`). Its first state
  points a scroller (`$20E664`) at the rough list (`$224B00`, line pointers `$225059`…). Its credits state calls
  `$20E6C4` for the polished list (`$224680`), and a trigger pull skips it. ✓ Reached for real (below), the ending
  showed only the polished list; the rough list didn't appear, so when it's used is still open. ○
- **Game options include VIOLENT MODE**, and DIP switch 3 is STAGE SELECT. Both are normal operator settings.
- **Street mode:** the Japanese Sega CD version has a Street mode. The arcade JAA set has no "STREET"
  text.

## ★ New: the debug section skip ✓

Gameplay is phase 2 of `$C00001`. Its state is at `$C00002` (3 = playing, 4 = section over), and the section number
is at `$C00022`. Normally the scroll position ends a section (`$2054A4`). With the debug flag set, `$204102` also
ends it when `$D5A001` bit 5 is low and Service 1 is newly pressed (bit 4 of `$D5A002`).

MAME wires nothing to `$D5A001`: it reads `$FF`, and MAME's "Service 2" is a bit of `$D5A002` instead. So the test
clears bit 5 with a read tap. If the bit is held low all the time, the stage title card waits for a trigger pull.

Each press ended the section. The end-of-section substates ran (`$C00003`, table `$20C7D8`), and the next section
loaded. Substate 2 (`$20C93C`) counts down the word at `$C00006`, then adds 1 to `$C00022` and checks table
`$2257C8` to choose between the next section and the end of the stage. After a stage's last section, the game went
back to the STAGE SELECT screen (DIP switch on). Sections reached, in order: 00–05, 0F–10, 07–08, 11–16, 05–07,
10–11 and 08–0E.

`$C00006` is that countdown, not the lives. Test: [`tools/tests/le2_arcade_walk.lua`](../tools/tests/le2_arcade_walk.lua).

## ★ New: the ending reached ✓

After a stage, substate 9 (`$20CC86`) calls `$20C73C` to decide whether the game is over:

- with STAGE SELECT on (`$C0129E` set), every one of the 23 section-clear counters at `$C01108` (one per section,
  added to by substate 2) has to be nonzero;
- with it off, the section number has to have wrapped back to 0 after section `$16`.

If so, substate 10 runs the ending; if not, the game picks the next stage (`$20C9B4`). With the switch off, the walk
went through the sections in order: 00–04, 05–06, 07, 08–0E, 0F, 10, 11–16. The ending started as the counter
wrapped, at frame 19,597. It shows the rank screen ("U.S. MARSHAL"), the "LETHAL ENFORCERS II / GUN FIGHTERS /
DEVELOPMENT STAFF" roll with CAST and SPECIAL THANKS, and KONAMI © 1994, then goes back to the stage-select screen
and THE BANK ROBBERY.

![The ending: rank, credits and KONAMI screens](images/le2arc_ending.png)

Two things stood in the way, and the run gets past both with RAM writes, logged as it does them:

- **Section 0E is a quick-draw** against three gunmen ("WHEN WE DRAW START SHOOTIN"). Skipping it counts as a
  loss: state 4 starts at substate 1, "YOU LOSE" shows, and the section is replayed. Shooting before the draw is a
  foul ("YOU CAN'T SHOOT TIL WE DRAW", text at `$22C722`). Scripted fire, timed from the draw signal or not, never
  won. So on a loss the run sets substate 2, the path a win takes. ✓ (assisted)
- **The tally's countdown.** Substate 5 (`$20CAAA`) reloads `$C00006` only for a player still in the game
  (`$C0002B`, through `$20C284`). With no one in, the countdown went below zero and would have taken about 18
  minutes to run out: the "hang" of the earlier walk. The run sets it to 1.

So no code or key reaches the ending; it's an ordinary end of the game. Test:
[`tools/tests/le2_arcade_ending.lua`](../tools/tests/le2_arcade_ending.lua).

## Debug panel controls ✓

The panel the tools read (`$D5C000`) is P1's joystick in MAME: bits 0–3 Left, Right, Up, Down; bit 5 Button 2;
bit 6 Button 3; bit 7 Start. **Bit 4 (Button 1) isn't wired in MAME.** The panel is active low (the game inverts it
at `$201A66`), so a MAME read tap that clears bit 4 of `$D5C000` for two frames presses it. Observed with the debug
flag on:

- **★ Pause (bit 4, attract or gameplay):** while the toggled byte is set, the main loop skips the whole mode
  dispatch (`$201B34` → `$201BB8`), so the game stops dead. In attract, the screen changed over 60 frames in the control
  span, then stayed identical for five seconds after one press, and moved on again after a second press. ✓ (input
  forced in the emulator)
- **Object viewer, bit 4:** steps KIND up (`00` → `01` → `02` → `03` for three presses), the other way from Button 2. ✓

- **Object editor (mode 4):** Right spawns the next actor kind into the stage. The first press brought in an
  "INNOCENT VICTIM".
- **Object viewer (mode 5/6):** Up/Down move between KIND, ACT and the TM/OS table; Button 2 changes ACT;
  Button 3 steps into the table.
- **Character viewer (mode 3):** Button 2 flips between the two font pages (FLH `00`/`01`), Button 3 changes the
  selected glyph, and the d-pad moves the cursor. It only shows the 8×8 font layer, with nothing unusual there.

![Object editor spawning an actor](images/le2arc_mode4_spawn.png)

![Paused: the same frame five seconds apart; then the object viewer at KIND 00 and, after three presses, 03](images/le2arc_button1.png)

Test: [`tools/tests/le2_arcade_button1.lua`](../tools/tests/le2_arcade_button1.lua).

## `$2201FC` is the title switch ✓

Flipping it in MAME (after the power-on ROM check, which otherwise fails on 26B) changes the title: 1 shows the
*Gun Fighters* logo and voice, 0 shows the Japanese *The Western* logo. It picks between two sprite layouts
(`$223E40` / `$223E94`) and two sound IDs (`$3A0` / `$3A1`).

![Title with the flag at 1 and 0](images/le2arc_title_flag.png)

## All 67 object kinds ✓

The object viewer (mode 5/6) shows each kind's first action. KIND is `$C03DEC`; P1 Button 2 steps it down, and
bit 4 (Button 1, forced as above) steps it up. Each kind's 3-letter name is in the list at `$22E24B`, and its actions are
read from the table at `$2254A4` (12 bytes per kind). Test:
[`tools/tests/le2_arcade_object_kinds.lua`](../tools/tests/le2_arcade_object_kinds.lua).

![All 67 kinds in the object viewer, numbered in hex](images/le2arc_object_kinds.png)

- **Kinds 0–4 draw nothing in the viewer** (NHT, MSK, HIT, GLS, "3D "); play uses all five. **Kind 5 (TRN)** is a
  solid black L-shaped block, used in the Train.
- **Kind `$24` (SKL) is a black skeleton.** The Genesis version's Hide-Out has skeletons (stage 5, section 5).
- To see which kinds play uses, ten-minute MAME runs of each stage (from the STAGE SELECT screen, lives held) logged
  every read of a kind's entry in `$2254A4` ([`tools/tests/le2_arcade_stages.lua`](../tools/tests/le2_arcade_stages.lua)).
  52 kinds turned up. The 15 that didn't are `$11` (BMI), `$16` (BGN), `$21`–`$24` (BWB, BWD, BWE, SKL), `$26`–`$28`
  (BS1–BS3), `$2A` (BS5), `$2C` (GMF), `$2E` (GME), `$33` (GCC), `$41` (GWH) and `$42` (GMC). Random fire never
  clears a stage, so the runs only saw each stage's opening sections.
- **Most of those 15 are placed in the stage data** (12-byte spawn records, kind at byte 4, ending `00 00 10 00`):
  BMI, BGN, BWB, BWD, BWE, BS1, BS5, GME and GWH all appear in records at `$226C98`–`$22BAC2`. **The skeleton is
  used:** event code at `$213466` (in the later-stage code no run reached) spawns nine SKL in slots 1–9 from the
  records at `$229FAC`, plus one more in another action. GMF and GMC turn up only in the object editor's own list
  (`$22E344`). BS2, BS3 and GCB are in no record, but neither is BS4, which play did show, so bosses are spawned
  some other way; those three stay unsettled. ○

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. Two runs of `le2` (coins, start, and the guns aimed and fired at random) were stopped after about 80 minutes,
with 16–17 GB of trace each; they ran 9,540 distinct instructions. The largest never-run code is the debug viewers
above (modes 3–6, `$217BEA`–`$21B5B2`). The rest (`$207D7A`–`$216CBC`) is mostly later stages, which random fire
doesn't reach; it wasn't identified further.

## Not done

- **Unused graphics:** the sprite ROMs are now decoded in [graphics.md](graphics.md#arcade) (a turning cowboy, the
  debug font's FIX VRAM / VRAM A / VRAM B / OBJ labels), with the palettes found and the cowboy drawn in colour.
  The background tiles were logged over five runs, then over two walks with the section skip (78% of the
  non-blank codes); the walks didn't reach every section.
