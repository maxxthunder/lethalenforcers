# Lethal Enforcers I & II (PlayStation): secrets report

Discs checked: USA (`SLUS_002.93`), Japan (*Lethal Enforcers Deluxe Pack*, `SLPM_860.25`) and the 1997-01-31
prototype. Method: data tracks extracted with the CHD reader, an ISO9660 lister, MIPS disassembly of each PS-X EXE
(capstone), and BizHawk runs (Octoshock core, BIOS SCPH-5501).

✓ seen in an emulator or verified byte by byte · ○ read from the code

## The source archive in DUMMY.DA ✓

Both retail discs have a 48,448,875-byte `\CDDA\DUMMY.DA`, the same file on each. It isn't padding: it's an ARJ
archive (created 1997-01-20) holding two stored ARJ archives, `01-18-97.ARJ` and `01-19-97.ARJ`. They're two snapshots of the
port's development directory (947 and 1,042 files, about 39 MB each), and WinRAR extracts them. That the file is an
archive was already reported elsewhere; what follows is what's inside. The prototype's `DUMMY.DA` (42 MB) is all
zeros.

**What's in it:**
- **C++ source** for the whole game: `LE.CPP` (main loop, dated in its header to 16 January 1997, by Geoffroy Audy),
  13 modules (`MODULES`), 40 headers (`INCLUDE`), compiled `OBJ` files, the link file, the makefile, and the built
  `LE.CPE`.
- **Stage scripts** for both games (`SCRIPT`, `SCRIPT/LE2`), with the script compiler and its language reference
  (`UTILS/SCRIPT.DOC`, 25+ instructions such as `loadKRT`, `Link`, `ScrollBKDTo`, `AddEnemyLife`).
- **Raw assets:** backgrounds, sprite sources, sound banks (`.VAB`) and sequences, plus `BACKUP` copies.
- **In-house tools** (`UTILS`): sprite, hit-map and background editors, compressors, a sound placement tool, and
  their docs. `GUNS.DOC` (March 1996) is a frank guide to Konami's light gun on the PlayStation. `SFXVOICE.DOC` maps the
  24 sound voices. `LISTDONE.DOC` (May 1996) lists the work done so far and mentions a possible Saturn version.
  `TROG` is a to-do list with "Arcade & street mode" and the LE2 title still unchecked. `ALGO` outlines the main loop.
  One file is a personal note unrelated to the game.
- **Trivia:** the LE2 bank robbers' sprite files are named after staff (`BMBOLF`, `BMGALO`, `BMJUN`, `BMKEVN`,
  matching credited names). The screenshot routine (`SCRNSHT.H`) is headed "BROKEN HELIX", another Konami Computer
  Entertainment Chicago PlayStation game, so it was probably shared between the two.

The 18 January and 19 January snapshots differ only slightly. On the 19th, movies are switched on
(`#define PLAY_MOVIES`), `MEMSTART` moves from `$8009A000` to `$80093000`, a kill counter is added to the script
engine, and the LE2 bank sprites are reorganised.

## ★ Debug overlay ✓

The source has a developer mode. In `INCLUDE/CONTROLL.H`, **R2 toggles `debug`**, and **holding L2 opens a VRAM
viewer** (the right-hand d-pad buttons scroll the display over video memory). With `debug` on, every frame prints
the frame rate and polygon, sprite and draw-mode counts (`DB.CPP`), and gameplay adds free memory, the frame counter
and per-character data.

**The released discs keep the overlay but lose the switch.** In the US executable, `debug` is at `$8006C1C4` (gp+0).
It's read by 13 calls to the frame swap, but nothing ever writes to it, and the VRAM viewer's right-hand limit (728) appears nowhere, so the viewer was cut too. ○
Forcing it on in BizHawk shows the overlay over the attract-mode demo (`Frame/Sec: 60`, `total polys`,
`total plains`, `total sprs 32`, `total drmodes: 28`).

- **GameShark (USA):** `8006C1C4 0001`
- **GameShark (Japan):** `8006B8BC 0001` ○ (same code; Japan's gp is `$8006B8BC` and it never writes it either)

![Left: US retail with the flag forced, in the attract demo. Right: the prototype's title with the flag forced, adding its J/K/L fade counters.](images/ps1_debug_overlay.png)

**The prototype** keeps the fuller version. Its executable still has the gameplay lines ("Topmemory", "FrameCounter")
that retail dropped, and its title loop prints J/K/L palette-fade counters. It has no write to the flag either, so the
R2 toggle had already gone by 31 January. ✓ (title) / ○ (gameplay lines: the prototype ignored the standard pad, so a
stage wasn't reached)

## ★ Uncalled code in the retail build ○

- **Script dump** (`$8001ECB0`): prints "Current Inst", "Loop Inst" and the current script instruction's
  parameters (`SCRIPT.H` `ScriptDump`). No call or pointer reaches it.
- **Screenshot to the PC** (`$80017288`): writes `c:\temp\screen.tga` over the dev kit link (`PCcreat`). No call
  or pointer reaches it. (The filename string itself was already known.)
- **Anti-piracy warning** (`$800268C4` US, `$80026268` Japan): loads `\SPRITES\WARNING.TIM` and shows it. Neither
  build calls it. The US disc has the image, a British-English piracy notice of the kind used on European releases;
  on the Japanese disc the file entry points at sector 0 (an empty stub). ✓ (image) / ○ (uncalled)

![The unused warning screen on the US disc](images/ps1_warning_unused.png)

## USA vs Japan

- **Title:** the US executable loads `\VRAM1\MAINTITL`, Japan loads `\VRAM1\MTITLJPN`. Both discs carry both
  title files, byte-identical, so each has the other's title unused. ✓
- **Licence string:** "for North America area" vs "for Japan area". ✓
- **Every stage `.VRM` is 16 KB larger in Japan;** the `.RAM` files are identical. The extra block's purpose wasn't
  identified.
- The executables differ in many places, but the parts checked are compiler inlining differences, not features.
  The strings are otherwise the same: English menus, the same options (Game Mode Arcade/Street, Blood Mode,
  difficulty, gun calibration).

## The 1997-01-31 prototype

- A different disc layout: one `PSX.EXE`, stage data as `.LRF` files in `SCRIPT/LEVELLE1` and `SCRIPT/LEVELLE2`, and
  the sound effect sources (`.C`, `.H`) in `SOUNDFX`. There's no `MOVIES` folder.
- The title differs: the LE1 cabinet's screen reads "PRESS START TO BEGIN" and the LE2 cabinet's screen is green
  with no Konami logo. ✓ Hidden Palace's release notes already list the title, menu and startup differences.
- The options still say "Bloody Mode" (retail: "Blood Mode"). ✓ (string)

## Not done

- No Europe disc to check whether it calls the warning screen.
- Reading the whole source for features cut before release; this pass covered the debug paths.
- The prototype's gameplay: it didn't respond to the standard pad in BizHawk.
