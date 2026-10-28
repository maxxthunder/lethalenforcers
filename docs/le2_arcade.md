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
| `$2201FC` | none | EAA 1, JAA 0 | Export build. Read by the attract and legal-notice code; not traced. |
| `$2201FD` | `$2201F4` | 0 | **Debug mode.** See below. |
| `$2201FE` | `$2201F5` | 0 | Hides the "© 1994 KONAMI / ALL RIGHTS RESERVED" lines and the regional legal warning. |

With the debug flag set (✓ that the joystick panel is then read; the rest ○, from the code), it:

- reads the joystick panel every frame into `$C00C46`–`$C00C4B` (`$201A4E`);
- in attract or gameplay, makes panel bit 4 toggle `$C00B46` (`$201B08`), probably a pause or freeze;
- in gameplay, makes panel bit 5 reset the stage's substate (`$20427E`);
- makes the boot RAM test skippable through a DIP switch (`$200C36`), and stops the game from hanging when the
  RAM/ROM check fails (`$201022`);
- freezes a countdown while `$D5A001` bit 6 is clear (`$202E44`; MAME doesn't expose that bit);
- jumps a stage to state 4, probably a skip, when Service 2 (`$D5A001` bit 5) is held with a trigger
  combination (`$204102`);
- with Coin 1's bit (`$D5A001` bit 0) clear, uses the DIP switch high nibble (`$D5A000`) in place of a value
  compared in object selection (`$206DCA`);
- relaxes a check at `$203668`.

## Other notes

- **Two credit lists:** the polished "DEVELOPMENT STAFF" roll with full names and SPECIAL THANKS, and a rougher
  "LETHAL ENFORCERS 2 / DEVELOPMENT STUFF" [sic] list with short names and "ACTORS & ACTORESS" [sic]. Both are
  drawn by the ending routine (`$20E76C`); not checked on screen.
- **Game options include VIOLENT MODE**, and DIP switch 3 is STAGE SELECT. Both are normal operator settings.
- **Street mode:** the Japanese Sega CD version has a Street mode. The arcade JAA set has no "STREET"
  text.

## Not done

- Full control mapping of the three debug screens.
- What `$2201FC` changes exactly.
