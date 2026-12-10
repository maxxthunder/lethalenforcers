# Lethal Enforcers I & II: secrets summary

Hidden codes, debug screens and leftovers found by disassembling every version in `roms/` and checking each find in
an emulator. Each version has its own report with addresses and proof; this page is the short version.

✓ entered in an emulator · ○ read from the game's data, not entered · ★ not found documented anywhere checked
(2026-10-28): GameFAQs, Sega Retro, GameHacking.org, and web searches that turned up
Cheat Happens, Cheat Code Central, Neoseeker, GameSpot, Almar's Guides, Hidden Palace and the MAME forums. Absence from those isn't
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
| LE I | Genesis | **Start on any section:** Game Genie CTBT-AA6E + stage code + SA0A-BEVN … SA0A-BTVN; Europe versions of every code | ✓ ★ |
| LE II | Genesis | **Section select that survives the attract demo:** CTBT-AA6G + M28A-BDP0 + VT8A-BDP6 + AA8A-AAF4 … | ✓ ★ |
| LE II | Genesis | **Infinite credits:** Game Genie CTBT-AA6G + JAET-AY12; **wait for A+B+C** script command | ✓ ★ |
| LE I | Arcade (earliest sets) | **Developer stats page** nothing calls | ✓ ★ |
| LE I & II | PlayStation | **Debug overlay** whose R2 switch was removed: GameShark 8006C1C4 0001 | ✓ ★ |
| LE I & II | PlayStation | **The 19 January 1997 build** from the hidden source archive, booted: R2 debug, L2 VRAM view, early LE2 stages | ✓ ★ |
| LE I & II | PlayStation | **Anti-piracy warning** nothing calls: GameShark 80026D10 9A31 + 80026D12 0C00 | ✓ ★ |
| LE II | Sega CD | **Japan's disc keeps the level-select code but never checks it;** the US code sets Street mode's flag | ✓/○ ★ |

## Lethal Enforcers

### Genesis ([report](genesis.md))
- ★ **NO DAMAGE** in the 1993-08-13 beta: C on the title menu (or during pause) toggles invincibility. Removed
  from the retail ROMs. ✓
- Stage select (known): decoded the Game Genie codes. The STAGE/SECTION labels only exist in the beta.
- Game Genie codes for NO DAMAGE, infinite credits and infinite ammo, with the master code for the boot-time ROM
  checksum (the reason patches made at power-on gave a red screen). The USA player 1 codes overlap GameHacking.org's
  list; ★ the player 2 and Europe codes are new. ✓
- ★ **Start on any section** from the title (the stage codes were known); Europe versions too. ✓
- ★ The stage select's STAGE/SECTION labels and numbers restored in retail by a ROM patch. ✓
- Beta and retail code differ only in the known NO DAMAGE and stage-select parts; their stage scripts are identical; the Sega CD's differ in CD-audio and disc-file commands and wait lengths, compared command by command. ○
- No button codes in retail.

### Super Nintendo ([report](snes.md))
- Pause code (known, GameFAQs, which lists it wrong): Up ×3, Down ×3, Left-Right ×3, B-A ×4 restores credits to 8. ✓
- ★ The known USA Game Genie codes ported to the **Europe and Japan** ROMs: no damage, bullets, invincible and keep weapon tested on both with the gun firing; the civilian code is read from the code only. ✓/○
- ★ **Civilian-penalty toggle:** pause, A Y A Y L R L R X B B B B. ✓
- ★ **Section select** on the Stage Select screen. ✓
- ★ **Uncalled debug routine in the Europe and Japan releases:** Select toggles civilian penalties. ○
- ★ **Uncalled debug-key handler**, made live by patching in a call: Select+R skips the section, Select+X turns on
  NIGHT VISION, Select+B opens a large-sprite viewer. ✓
- **Text decoded** ([`tools/snestext.py`](../tools/snestext.py)). The NIGHT VISION banner turned out to be normal
  gameplay in the Chemical Plant. ✓
- ★ **Third debug screen**, mode 17 ("OBJ"/"BG1" test): FF62-1F04. ✓ The other two (Sound Check FD62-1F04, Gun
  Check D562-1F04) were already known.
- Code coverage of every mission: the biggest never-run object is just the civilian "CAUTION!" banner; two effect
  kinds (a dropped and a thrown object) are cut leftovers with no graphics. ✓
- ★ The two stage events no run had fired, reached in play: `$12` opens the baggage cart's window in mission 3 for a
  gunman, `$0A` opens the sky for mission 5's attack helicopter. Both normal play, not cut content. ✓

### Sega CD ([report](segacd.md))
- The "Alt" disc is the same disc with its audio shifted by 1,411 samples; the data track is identical. ✓
- The Genesis stage select still has its **STAGE/SECTION labels** here. With two bytes patched (5 → 7) it works:
  stage 3 section 1 started midway through the airport stage. ✓
- The game runs on the sub CPU, with the Genesis variables moved to PRG-RAM `$018000`+.
- No codes, and no NO DAMAGE.
- **Japanese disc:** a later build. ★ It restores four enemy turn commands in stage 5-3 that the US disc lost (the
  Genesis carts have them) and gives one stage 1-1 frame new hit boxes. Reset moves from A+B+C+Start to the
  console's Reset button. The stage-select patch works two bytes earlier. ✓/○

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
  input, the pause (Button 1, a bit MAME doesn't map) and the section skip ✓, the rest ○. Tool controls partly mapped.
- ★ **Section skip:** with debug mode on, `$D5A001` bit 5 low plus Service 1 ends the section. Walking with it
  reached most of the game's sections. ✓
- ★ **The ending reached** with the skip, STAGE SELECT off: rank screen, the DEVELOPMENT STAFF and CAST roll,
  KONAMI © 1994, then back to stage 1. The quick-draw in section 0E counts a skip as a loss, so that one loss was
  turned into a win in RAM. ✓
- The neighbouring `$2201FC` is the title switch: *Gun Fighters* (1) or the Japanese *The Western* (0). ✓
- All **67 object kinds** shown in the object viewer, among them a black skeleton (SKL); 52 turned up in play,
  and most of the rest (the skeleton included) are placed by the stage data of later stages. ✓/○

### Genesis ([report](le2_genesis.md))
- Stage select, no damage and infinite ammo Game Genie codes (already on GameHacking.org), all confirmed on the Europe
  cartridge. ★ New: a section select that still works after the attract demo, and infinite credits. ✓
- ★ **View the ending:** CTBT-AA6G + B4XA-AADG puts the ending into stage 1-1. The real ending loops back to stage 1;
  the name entry was reached too, with nothing hidden. ✓
- ★ A **"wait for A+B+C"** script command: no script uses it, but command `$FFFF` reaches it; patched into stage 1,
  the stage holds until A+B+C. ✓
- "2PLAYERS JOYPAD1 & JOYPAD2" appears with a 3-button pad in port 2. ✓ Every script byte is referenced, there's no
  Japanese text, and the Sega CD scripts have the same sections. ○
- The Sega CD codes aren't in the cartridge. ✓
- ★ **Cut from the cartridge:** stage 5-5's post-boss scene (its three script sets all point at one stub), and an
  extra wave in 2-0 that only the disc has. ○

### Sega CD ([report](le2_segacd.md))
- Level select (known, Sega Retro): Up Up Down Down Left Right Left Right A B C on the title. ✓
- Blood mode (known, Sega Retro): A C B B Up Up Up Left Left A B C C on the title. Hits leave blood splats, as
  with the arcade's VIOLENT MODE. ✓ New here: how it works (flag `$B918`, splat object `$15B`).
- ★ The **Street mode** text is on the US disc, but no menu can reach it. ○ A full string check found no other
  unused text on the Genesis or CD. The CD credits drop two Genesis staff names (GAINSBOURG OUCHI, DEVI
  KOBAYASHI) for K. DIG IMAI and add eight Special Thanks names.
- **Japanese disc (*The Western*):** choosing STREET sets `$B916`, the flag the US level-select code sets (★ the
  shared flag; that the code replaced Street mode was already known). Japan keeps the code's button table but never checks it. ✓/○ Each disc
  also carries the other region's title graphics unused, and Japan fixes two negative-HP meter bugs. ○

## Lethal Enforcers I & II (PlayStation) ([report](playstation.md))
- The `DUMMY.DA` file on both retail discs is an ARJ archive (known) holding two January 1997 snapshots of the
  port's source: C++ code, stage scripts, assets, in-house tools and their docs. ✓
- ★ **Debug overlay:** the source toggles it with R2, but the released builds never write the flag. Forced on, it
  prints frame rate and polygon/sprite counts in play. GameShark `8006C1C4 0001` (USA), `8006B8BC 0001` (Japan). ✓
  A patch over an uncalled routine gives retail its R2 switch back ([`tools/tests/ps1_debug_r2.lua`](../tools/tests/ps1_debug_r2.lua)). ✓
- ★ **The 19 January build boots.** The archive's compiled build runs on a disc rebuilt from the archive's assets
  ([`tools/cpe2exe.py`](../tools/cpe2exe.py), [`tools/mkpsx.py`](../tools/mkpsx.py)). In it, R2 really toggles the
  overlay (with memory, frame counter and per-character lines in play) and L2 shows video memory. Its early LE2
  Bank, Saloon and Hide-Out play once the disc's directories fit libcd's one-sector cache; the Train is a stub. ✓
- ★ **Rock-paper-scissors** minigame in the source, never called; its sprite sheet includes a middle finger the
  code never shows. ✓
- ★ The retail **default high-score names** spell "Bien le bonjour à toute la famille" (French: "a big hello to the
  whole family"). ✓
- ★ Uncalled in retail: a script dump, screenshot and memory dumps to the developer's PC, and an anti-piracy warning
  screen whose European-style image is on the US disc; it runs when called (GameShark `80026D10 9A31` +
  `80026D12 0C00`). The LETHAL.STR intro movie is on both discs but never played. ✓/○
- ★ **Stage scripts compared** across the source, the prototype and retail. Retail drops the source's highway-chase
  bikers (Drug 4) and LE2's balcony-railing gimmick, mine-cart ride and working elevator, and adds crane-crate
  gunmen to Drug 1 and Gatling guns to the train. The guns LE2 enemies carried are written to a list nothing reads.
  ✓/○
- ★ Unused audio: an LE2 music cue (`SD2_Open`, 614) nothing plays, and two sound samples no cue reaches. The Konami
  logo movie is stopped 20 frames early. ✓/○
- The 1997-01-31 prototype keeps fuller debug output; its padding file is empty. ✓ Its title and menu differences
  are already listed by Hidden Palace.
- USA vs Japan: each disc carries both title screens and loads its own. ✓
- Code coverage in MAME: the code no run reached is both games' menus, intros and endings, the pause menu and LE2's
  gameplay (the runs only played LE1). ○

## Regional differences ([report](regions.md))
- ★ LE2 arcade: the Japanese set adds Japanese subtitles (seen in MAME: 「1873年」, 「西部には」, ...); the Asia set
  still calls them through an empty stub, and the US set removed them. Each region also has its own difficulty curve, and Japan
  inverts the stage-select and mirror DIP switches. ○
- LE2 Genesis: the US cartridge boots on Japanese consoles and hides its ™ there, as if a Japanese release was
  planned. ○ Its boot screen credits KONAMI (AMERICA),INC. where Europe says KONAMI CO.,LTD. ✓
- LE1 Genesis: PUSH START vs PRESS START, the legal line, a US-only ™, and PAL tuning. Nothing hidden.
- Sega CD / Mega-CD and PlayStation: see the Japanese-disc entries in their sections above.

## Graphics ([report](graphics.md))
- ★ LE1 Genesis: 19 unused sprite frames, now in their real colours, including a whole 4-frame animation of a man
  in a suit, motorcycle in-betweens, a full-body gunman and an orange fireball. Already cut in the 1993 beta. ○ Every
  character's unused frames (all but the fireball) now shown in game by pointing its script at them ✓
- ★ LE2 Genesis: 3 unused frames, a cowboy drawing and a falling pose at two sizes. ○
- ★ Arcade: in LE1, a crouching gunman frame, eight frames of a ski-masked robber leaning out to fire, and a
  77-tile character in sunglasses and a long coat with no frame data at all; in LE2, a cowboy turning with his rifle
  raised, now drawn by the game in its real colours (LE2's palettes are plain RGB in the program ROM) ✓. LE2's debug
  sprite font has FIX VRAM / VRAM A / VRAM B / OBJ labels. ○
- ★ LE1 Super Nintendo: an unused 8-frame armoured-car animation, an earlier drawing of the one the game streams in
  the airport mission;
  and Japanese gun-check text that the USA and Europe ROMs load but never show. ○

## Sounds ([report](sound.md))
- ★ LE1 Genesis: samples `$02`–`$1B` are never played and can't be picked in the sound test; four long samples
  (`$5E`–`$61`, 21–29 KB, likely voices) are only reachable from the sound test. ○
- ★ LE2 Genesis: about 40 samples (`$02`–`$20` and others) and two effects are never played in the game. Leftover
  enemy-script lookups suggest some were once used. ○
- LE1 Super Nintendo: every voice, music track and sample is used; effect `$34` "SIREN" is sound-check only. ★ Effect
  `$3C`, a short synth jingle, is in the sound program but nothing plays it (recorded in BizHawk). ✓/○
- ★ LE1 arcade: two songs (`$CA`, `$CB`) nothing plays, a 6 KB sample no command can reach, and a voice command
  (`$87`) the game still sends to an emptied slot. LE2 arcade: voice `$0371` is never sent. ○ ★ Both songs and
  the voice play when queued in MAME, and `$0371` is a recording of its own, not a copy of the lines it sits among. ✓
  These, and the Super Nintendo jingle, are in the codes page's sound room.

## Tools

- [`tools/letext.py`](../tools/letext.py): LE1 Genesis/Sega CD text decoder.
- [`tools/dis6309.py`](../tools/dis6309.py), [`tools/dis020.py`](../tools/dis020.py): arcade disassemblers
  (HD6309 for LE1, 68EC020 for LE2).
- [`tools/tests/`](../tools/tests/): one emulator script per find (BizHawk, Mesen or MAME, run with the nbajam
  runners in `D:/repos/nbajam/tools/emu/`).
- Screenshots: [`docs/images/`](images/).
