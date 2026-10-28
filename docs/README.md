# Lethal Enforcers I & II: secrets summary

Hidden codes, debug screens and leftovers found by disassembling every version in `roms/` and checking each find in
an emulator. Each version has its own report with addresses and proof; this page is the short version.

✓ entered in an emulator · ○ read from the game's data, not entered · ★ not found documented anywhere checked
(2026-10-28): GameFAQs, Sega Retro, GameHacking.org, and web searches that turned up
Cheat Happens, Neoseeker, GameSpot, Almar's Guides, Hidden Palace and the MAME forums. Absence from those isn't
proof nobody has found it.

## Highlights

| Game | Version | Find | Status |
|------|---------|------|--------|
| LE II | Arcade | **Three hidden debug tools:** character viewer, object editor, object viewer | ✓ ★ |
| LE II | Arcade | **Debug mode switch in ROM:** joystick panel, freeze, stage skip, RAM-test bypass | ✓/○ ★ |
| LE I | Super Nintendo | **Section select:** on Stage Select, hold Up, then B B B A B B B A Right Left | ✓ ★ |
| LE I | Super Nintendo | **No penalty for shooting civilians:** pause, A Y A Y L R L R X B B B B | ✓ ★ |
| LE I | Super Nintendo | **Third debug screen** ("OBJ"/"BG1"): Game Genie FF62-1F04 | ✓ ★ |
| LE I | Genesis beta | **NO DAMAGE:** press C on the title menu | ✓ ★ |
| LE I | Arcade (earliest sets) | **Developer stats page** nothing calls | ✓ ★ |

## Lethal Enforcers

### Genesis ([report](genesis.md))
- ★ **NO DAMAGE** in the 1993-08-13 beta: C on the title menu (or during pause) toggles invincibility. Removed
  from the retail ROMs. ✓
- Stage select (known): decoded the Game Genie codes. The STAGE/SECTION labels only exist in the beta.
- No button codes in retail.

### Super Nintendo ([report](snes.md))
- Pause code (known, GameFAQs, which lists it wrong): Up ×3, Down ×3, Left-Right ×3, B-A ×4 restores credits to 8. ✓
- ★ **Civilian-penalty toggle:** pause, A Y A Y L R L R X B B B B. ✓
- ★ **Section select** on the Stage Select screen. ✓
- ★ **Uncalled debug routine in the Europe and Japan releases:** Select toggles civilian penalties. ○
- ★ **Uncalled debug-key handler**, made live by patching in a call: Select+R skips the section, Select+X turns on
  NIGHT VISION, Select+B opens a large-sprite viewer. ✓
- **Text decoded** ([`tools/snestext.py`](../tools/snestext.py)). The NIGHT VISION banner turned out to be normal
  gameplay in the Chemical Plant. ✓
- ★ **Third debug screen**, mode 17 ("OBJ"/"BG1" test): FF62-1F04. ✓ The other two (Sound Check FD62-1F04, Gun
  Check D562-1F04) were already known.

### Sega CD ([report](segacd.md))
- The "Alt" disc is the same disc with its audio shifted by 1,411 samples; the data track is identical. ✓
- The Genesis stage select still has its **STAGE/SECTION labels** here. With two bytes patched (5 → 7) it works:
  stage 3 section 1 started midway through the airport stage. ✓
- The game runs on the sub CPU, with the Genesis variables moved to PRG-RAM `$018000`+.
- No codes, and no NO DAMAGE.

### Arcade ([report](arcade.md))
- Build dates for all nine revisions are already listed in MAME's set names, and the date shows on the power-on
  EEPROM check when Test is held. ✓
- The earliest set (`lethalenux`) has **GUN CALIBRATION** in place of GUN CHECK. ✓
- ★ The **developer stats page** in `lethalenux` and `lethalenua` (T T, T P, T CNT, A P T, ...), plus a palette
  step test, are never called. The stats page is shown on screen by patching it in. ✓

## Lethal Enforcers II: Gun Fighters

### Arcade ([report](le2_arcade.md))
- ★ **Three developer tools** that no code ever enters, opened by writing the mode byte `$C00000`: a character
  viewer (mode 3), an object editor (mode 4, KND ACT PTN FLP X Y ZM HUE) and an object viewer (mode 5/6). ✓
- ★ **Build switches** after the hex table: debug mode (`$2201FD`) and hide copyright (`$2201FE`). Debug mode
  turns on the joystick panel, a pause/freeze, a stage skip, a countdown freeze and a RAM-test bypass. Panel
  input ✓, the rest ○. Tool controls partly mapped. ✓
- The neighbouring `$2201FC` is the title switch: *Gun Fighters* (1) or the Japanese *The Western* (0). ✓

### Genesis ([report](le2_genesis.md))
- ★ An **orphaned "skip event while A+B+C held"** script command, one slot outside the command table. ○
- The Sega CD codes aren't in the cartridge. ✓

### Sega CD ([report](le2_segacd.md))
- Level select (known, Sega Retro): Up Up Down Down Left Right Left Right A B C on the title. ✓
- Blood mode (known, Sega Retro): A C B B Up Up Up Left Left A B C C on the title. Hits leave blood splats, as
  with the arcade's VIOLENT MODE. ✓ New here: how it works (flag `$B918`, splat object `$15B`).
- ★ The **Street mode** text is on the US disc, but no menu can reach it. ○ A full string check found no other
  unused text on the Genesis or CD. The CD credits drop two Genesis staff names (GAINSBOURG OUCHI, DEVI
  KOBAYASHI) for K. DIG IMAI and add eight Special Thanks names.

## Regional differences ([report](regions.md))
- ★ LE2 arcade: the Japanese set adds Japanese subtitles (seen in MAME: 「1873年」, 「西部には」, ...); the Asia set
  still calls them through an empty stub, and the US set removed them. Each region also has its own difficulty curve, and Japan
  inverts the stage-select and mirror DIP switches. ○
- LE2 Genesis: the US cartridge boots on Japanese consoles and hides its ™ there, as if a Japanese release was
  planned. ○ Its boot screen credits KONAMI (AMERICA),INC. where Europe says KONAMI CO.,LTD. ✓
- LE1 Genesis: PUSH START vs PRESS START, the legal line, a US-only ™, and PAL tuning. Nothing hidden.

## Graphics ([report](graphics.md))
- ★ LE1 Genesis: 19 unused sprite frames, including a whole 4-frame animation of a man in a suit, motorcycle
  in-betweens and a full-body gunman. Already cut in the 1993 beta. ○
- ★ LE2 Genesis: 3 unused frames, a cowboy drawing and a falling pose at two sizes. ○

## Sounds ([report](sound.md))
- ★ LE1 Genesis: samples `$02`–`$1B` are never played and can't be picked in the sound test; four long samples
  (`$5E`–`$61`, 21–29 KB, likely voices) are only reachable from the sound test. ○
- ★ LE2 Genesis: about 40 samples (`$02`–`$20` and others) and two effects are never played in the game. Leftover
  enemy-script lookups suggest some were once used. ○
- LE1 Super Nintendo: every voice, music track and sample is used; effect `$34` "SIREN" is sound-check only. ★ Effect
  `$3C`, a short synth jingle, is in the sound program but nothing plays it (recorded in BizHawk). ✓/○
- ★ LE1 arcade: two songs (`$CA`, `$CB`) nothing plays, a 6 KB sample no command can reach, and a voice command
  (`$87`) the game still sends to an emptied slot. LE2 arcade: voice `$0371` is never sent. ○

## Tools

- [`tools/letext.py`](../tools/letext.py): LE1 Genesis/Sega CD text decoder.
- [`tools/dis6309.py`](../tools/dis6309.py), [`tools/dis020.py`](../tools/dis020.py): arcade disassemblers
  (HD6309 for LE1, 68EC020 for LE2).
- [`tools/tests/`](../tools/tests/): one emulator script per find (BizHawk, Mesen or MAME, run with the nbajam
  runners in `D:/repos/nbajam/tools/emu/`).
- Screenshots: [`docs/images/`](images/).
