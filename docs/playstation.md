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

**The prototype** keeps a fuller version: with the flag forced, gameplay adds TOPMEMORY and FRAMECOUNTER lines, and
its title loop prints J/K/L palette-fade counters. It has no write to the flag either, so the R2 toggle had already
gone by 31 January. ✓

**★ The R2 switch can be put back in retail.** The US executable reads the pad into `$8006D03A`–`$8006D03B`
(active low; R2 is bit 1 of `$8006D03B`, L2 bit 0). A 17-instruction handler written over the uncalled `\IMAGE.RAM`
dumper (`$800100C4`, see [below](#-uncalled-code-in-the-retail-build-)) flips `debug` when R2 goes down, reloads
`a1` from it and jumps on to the frame swap (`$80037118`). Pointing the 13 frame-swap calls that pass `debug` at
the handler makes R2 turn the overlay on and off, as the source intended. It's too long for a GameShark code (47
lines), so it's a Lua patch: [`tools/tests/ps1_debug_r2.lua`](../tools/tests/ps1_debug_r2.lua). ✓ The VRAM viewer
on L2 isn't restored; its code is gone.

## ★ The 19 January build, booted ✓

The archive includes the build made from the 19 January source (`LE.CPE`, SN Systems format). It loads loose files
named like the source tree (`\BACKGRND\…`, `\SPRITES\…`, `\SCRIPT\*.SCP`), so it can be booted on a rebuilt disc:
1. [`tools/cpe2exe.py`](../tools/cpe2exe.py) converts the CPE to a PS-X EXE (entry `$80010008`).
2. [`tools/mkpsx.py`](../tools/mkpsx.py) builds a raw mode-2 disc from it. It takes the source tree's `BACKGRND`,
   `SPRITES`, `SCRIPT` and `SOUNDFX` folders, the prototype's `CDXA` music and the US disc's `MOVIES`, all copied as
   raw sectors.

Of the 86 files the build names, only two LE2 stage scripts (`STAGE1.SCP`, `MINE6.SCP`) and a debug dump file are
missing.

It boots in BizHawk to a sheriff's-badge intro, the two-cabinet title, and playable stages (tested: LE1 bank). On a
standard pad the d-pad moves the cursor, **R1 fires** and Cross reloads. Here the source's developer keys work:
- **R2 toggles the debug overlay.** In play it shows TOPMEMORY, FRAMECOUNTER, VCNT, each character's
  CHARACTERISTICS and LIFEPOINTS, then frames per second and polygon, sprite and draw-mode counts.
- **Holding L2 shows video memory** in place of the screen; the right-hand buttons scroll it.

![Left: the 19 January build with R2's overlay in play. Middle: L2's VRAM view. Right: the 31 January prototype with its flag forced.](images/ps1_jan19_build_debug.png)

Test: [`tools/tests/ps1_jan19_build.lua`](../tools/tests/ps1_jan19_build.lua).

**LE2 in this build** has a stage select of five stages (The Bank Robbery, The Stage Hold-Up, The Saloon Showdown,
The Train Robbery, The Hide-Out) and borrows LE1's red title screen; its own title was still on the to-do list.

![LE2 in the 19 January build: the borrowed title, the stage select, and the bank's loading screen](images/ps1_jan19_le2.png)

**★ Four of the five stages play.** On the first rebuilt disc, the Bank and the Saloon stopped at LOADING and then
went white. The game hadn't hung: an address error in the palette fade (`$8003B6B0`), on characters whose sprite
files had never loaded. The build finds files with libcd's `CdSearchFile`, which caches a directory by reading only
**one 2,048-byte sector** of it (`$8004CDEC`, at most 64 entries). The LE2 sprite folders hold 38–60 files, and with
the usual 60-byte records (the XA field included) the later ones fell into a second sector, so `BMJUN`, `BMKEVN`,
`BMLONG` and `GWMARL` were never found. The file opener (`$8002FC98`) doesn't check, and reads on from wherever the last search left off.
The development setup presumably had no such limit.

- `tools/mkpsx.py` now leaves the XA field off ordinary files (46-byte records), so the Bank and Saloon folders fit
  one sector. Both stages then play. ✓
- The Hide-Out's 60-file `SPRITES\LE2\MINE` can't fit. With `--span` (directory records run on across the sector
  boundary) and a RAM patch that makes libcd read two sectors into free memory at `$801F0000`, it plays too. ✓
- The Train Robbery loads, but its script (dated 17 January) is a stub: the background, a cow, the engine parts and
  music, and empty headings for the wagons. It shows the HUD over black. ✓
- The Stage Hold-Up still has no script.

The stages take about 40 seconds to load. The disc leaves off only non-game files: the script compiler and its batch
files, and seven sound-source folders (`SOUNDFX\LE1Q*`). LE1 still plays on it.

![The 19 January build's LE2 stages: the Bank Robbery, the Saloon Showdown and the Hide-Out](images/ps1_jan19_le2_stages.png)

Test: [`tools/tests/ps1_jan19_le2.lua`](../tools/tests/ps1_jan19_le2.lua) (the libcd patch is in it).

## Cut and changed between the source and retail ○/✓

From the source compared against the US executable (addresses = file offset + `$8000F800`):
- **★ A rock-paper-scissors minigame** (`INCLUDE/RPS.H`): two hands cycling on a green screen until Start. It's
  never included or called, and retail has neither the code nor `RPS.TIM`. Its sprite sheet has a **fourth hand, a
  raised middle finger**, which the cycling code (`(n % 15) / 5`, so 0–2) never shows. ✓ (graphics)

![RPS.TIM from the source tree](images/ps1_src_rps_hands.png)

- **★ The default high-score names hide a message.** In the source, the LE1 table holds the developers' initials
  (GEF, ERC, MKY, …). Retail replaced them (table `$8006E37C`): BIE NLE BON JOU RAT OUT TEL AFA MIL LE. reads "Bien le
  bonjour à toute la famille", French for "a big hello to the whole family". The LE2 table (`$8006E3F4`) is MIK
  KER KIT GEF BEN ZAB M.M DOG. ✓
- **LE2 bonus stages:** the source has no bonus stage scripts. In retail they're in the level tables but outside
  every level's range; Arcade mode patches the counts (`$80027640`) to pull BONUS1 and BONUS2 into the Stage and
  Train levels, and Street mode doesn't. ○
- **Demos:** the source records demos (`RECORDDEMO`, writing `FLUSH.DMO` over the dev link) and plays three LE1 demos.
  Retail plays twelve, six per game, on Hardest difficulty (`$80027260`), with 30 credits instead of 99. ✓
- **The LETHAL.STR intro movie** plays after the Konami logo in the source, but retail never names it, so the movie
  is unused on both retail discs. ✓
- **Hall of Fame name entry** is commented out in the source and still on the to-do list. ○
- **Options:** "Bloody Mode" became "Blood Mode", and "Controll configuration" was fixed. All eight difficulty levels
  survive, and the defaults changed: difficulty Medium hard → Medium, effects 127 → 90, music 64 → 90, starting
  game LE2 → LE1. The source's gun calibration screen was replaced by AIM AT CENTER / AIM TEST. ✓
- **The pause menu** lost "Controller setup" and gained a "Quit Game?" confirmation. ✓
- **More uncalled dumpers in retail**, added after January: `\IMAGE.RAM` (`$800100C4`) and `\VRAM.DMP`
  (`$800380E0`), plus `\SPRFLUSH.CD` (`$80046E28`). All write over the dev kit link and nothing calls them. ✓
- **The light-gun note** (`UTILS/GUNCRYPT/GUNPS.TXT`, the tree's one Japanese file) explains how to read Konami's
  Hyper Blaster in the vsync callback. It credits the method to the *Crypt Killer* team. ○

## ★ Uncalled code in the retail build ○

- **Script dump** (`$8001ECB0`): prints "Current Inst", "Loop Inst" and the current script instruction's
  parameters (`SCRIPT.H` `ScriptDump`). No call or pointer reaches it.
- **Screenshot to the PC** (`$80017288`): writes `c:\temp\screen.tga` over the dev kit link (`PCcreat`). No call
  or pointer reaches it. (The filename string itself was already known.)
- **Anti-piracy warning** (`$800268C4` US, `$80026268` Japan): loads `\SPRITES\WARNING.TIM` and shows it. Neither
  build calls it. The US disc has the image, a British-English piracy notice of the kind used on European releases;
  on the Japanese disc the file entry points at sector 0 (an empty stub). ✓ (image) / ○ (uncalled)

![The unused warning screen on the US disc](images/ps1_warning_unused.png)

**★ The warning runs.** Pointing the boot code's Konami logo call (`jal $800F1DA4` at `$80026D10`) at the routine
shows the notice for about 5 seconds in place of the logo, and the game then loads normally. The routine still works.
- **GameShark (USA):** `80026D10 9A31` + `80026D12 0C00` ✓

Test: [`tools/tests/ps1_warning_screen.lua`](../tools/tests/ps1_warning_screen.lua).

![Left: the warning in game, from the GameShark code. Middle and right: R2 turning retail's debug overlay on and off again with the restore patch.](images/ps1_retail_patches.png)

## ★ Stage scripts: source, prototype and retail

Every stage script was decoded from all three builds and compared. Formats: a `.SCP` is "SCP", a 16-bit instruction
count and the instructions (opcode, then a path or `instparam[op]` 16-bit values); the prototype's `.LRF` is the same
script followed by its packed resources; in retail the script sits inside each stage `.RAM` at offset `$71F4`. ✓

The 19 and 31 January scripts are nearly identical (the prototype only drops the sound bank loads, and its Airport 1
and Chemical 1 are cut-down stubs). The big changes came after the prototype. Retail adds opcodes 36–40 (revive with
new hit points, an enemy muzzle flash, timed depth changes, and a move that follows the animation), and opcode 37
fills a carried-weapon list that nothing in the executable reads, so the guns LE2 enemies once dropped are gone. ✓/○

**Lethal Enforcers**
- **Drug 4 (highway chase):** the source chains the helicopter's damage zones, and destroying each one sends in an
  enemy biker from the left (`Link BIKE1 HELIZONE1 … -50 120`). Retail drops all eight links, so those bikers no
  longer appear. ✓
- **Drug 1:** retail adds a new gunman sprite set (`GUY.KRT`): two gunmen riding crane-carried crates across the
  screen, and one coming out of the warehouse door in place of the old door animations. ✓
- **Chinatown 4 (subway):** the boss, Chin, is unkillable until frame 3710 in retail. ✓
- **Airport 3:** the plane's takeoff moves after the end of the round and gets a sound; a worker gunman is removed. ✓
- **Bank 2:** a robber who comes out of a door at frame 2440 is removed (his door links remain). ✓
- **Chinatown 1** ends about 3 seconds sooner; **Chemical 1**'s gun pickups glide across on their own instead of
  riding the conveyor crates; **Airport 2** loses three box spawns and loads a gun pickup it never places. ○
- In the source, Chemical 3 loads the Chinatown sound bank by mistake. ✓

**Lethal Enforcers II**
- **Saloon 1** was rewritten: the balcony railing gimmick is cut (gunmen breaking the railing, a gun dropping from
  it), the chandelier and railing sprites become swinging doors, the poker players get their own sprites, and a
  knife thrower, an innocent and a gunman are removed. In the source, two knife throwers clone themselves instead of
  their knives, a bug retail fixes. ✓
- **The mines lose their moving machinery:** Mine 5's opening cart ride, Mine 4's rolling cart and Mine 3's working
  elevator cage are removed, each parked off-screen. ✓
- **Saloon 7 (the duel)** no longer shows the "draw" sprite or plays its sound, though the sprite is still loaded. ✓
- **The train** drops a horse, mounted bandits and an innocent the prototype loaded but never placed, and adds
  Gatling guns when the wagon wall is blown open. ✓
- **The bank** opens its curtains on timers instead of when gunmen die, and its troughs become unkillable. ○
- Retail removes every music command from the LE2 scripts. The source has no scripts for the stagecoach (`STAGE1`),
  the two bonus rounds, the skeleton-and-fireball boss (`MINE6`) or the ending (`MINE7`). ○

**Planned content.** The to-do list's "Subway chase" was already done (Chinatown 4, `DrawSubway`), and the three
missile types are all in use. There's no trace of the "Plane chase": no background type, script, sprite or string
in any build. ○

## Unused files and sounds on the retail discs

Checked against every name either executable can build: literal paths, the stage name tables (`$8006A050`), the
`.RAM`/`.DMO` names made by swapping the extension, and the sound bank names.
- **★ MOVIES\LETHAL.STR** (125 frames) is never played: neither executable nor the movie module `MOVIES.BIN` names
  it. ✓
- **★ The Konami logo movie is cut short:** it's played with an end frame of 122 (`$80026D0C`), but `KONAMI.STR` has
  142 frames, so the last 20 never show. Each 123-frame stage movie likewise loses its last frame
  (table `$8006C520`). ✓/○
- **★ LE2 music cue `SD2_Open` (614)** is in `LETHAL2.H` and `LETHAL2.BIN`, but no code loads it (no `$266`
  anywhere, and the stage music table doesn't produce it). Every other cue from 500–522 and 600–621 is used. It's
  probably an unused LE2 opening theme. ○ Not listened to.
- **★ Two sound samples nothing can play:** `SFXLE1_2\CHEMICAL` sample 17 (about 1.8 s; its only tone has no cue,
  and cue 116 is blanked) and `SFXLE1_1\CHINA` sample 15 (about 0.7 s; no tone uses it). Neither is in any other
  bank. ✓ Not listened to.
- **Loose sprite files** `SPRITES\ARROW.KRT`, `GUNS.KRT` and `TOMAHK.KRT` (and their empty `.SLK` link tables) are
  never loaded; their data is already inside the stage snapshots. ✓
- **Placeholders:** the 18 `SFX*\*.XA` files are looked up but are all 2,048 zero bytes. `CDXA\LETHAL1.H` and
  `LETHAL2.H` are the build's C headers. Many cues are blanked, mostly in the LE2 boss banks `STAGEBS` and
  `HIDEOUTB`, with 48-byte stub samples left behind. ✓
- **A broken cue:** `SFXLE1_1\SHOOTING` cue 102 points at tone 2, but the bank has only tones 0 and 1. ✓

## USA vs Japan

- **Title:** the US executable loads `\VRAM1\MAINTITL`, Japan loads `\VRAM1\MTITLJPN`. Both discs carry both
  title files, byte-identical, so each has the other's title unused. ✓
- **Licence string:** "for North America area" vs "for Japan area". ✓
- **Every stage `.VRM` is 16 KB larger in Japan.** These files are video-memory snapshots, and the extra block is
  the same in all 62: a copy of the standard PsyQ debug font, at VRAM (832,256). Both executables load that font
  there anyway, so the Japanese snapshots were simply taken while it was resident. The `.RAM` files are the same size
  but differ, starting with VRAM handle numbers shifted by one, consistent with the font taking a handle first. ✓
- The executables differ in many places, but the parts checked are compiler inlining differences, not features.
  The strings are otherwise the same: English menus, the same options (Game Mode Arcade/Street, Blood Mode,
  difficulty, gun calibration).

## The 1997-01-31 prototype

- A different disc layout: one `PSX.EXE`, stage data as `.LRF` files in `SCRIPT/LEVELLE1` and `SCRIPT/LEVELLE2`, and
  the sound effect sources (`.C`, `.H`) in `SOUNDFX`. There's no `MOVIES` folder.
- The title differs: the LE1 cabinet's screen reads "PRESS START TO BEGIN" and the LE2 cabinet's screen is green
  with no Konami logo. ✓ Hidden Palace's release notes already list the title, menu and startup differences.
- The options still say "Bloody Mode" (retail: "Blood Mode"). ✓ (string)

## Code coverage ○

MAME's `psu` driver runs the retail disc (its CD-controller program is `psx_cd.zip`, BIOS in `psj.zip`). Three
debugger traces under random pad input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua), the
third without Left so the cabinet cursor drifts to LE2) ran about an hour each before being stopped, and reached
gameplay (the frame swap `$80037118`). Together they executed 34,882 distinct addresses, 28,628 of them in the
executable (`$80010000`–`$80084FFF`). [`tools/uncalled.py`](../tools/uncalled.py) now takes `mips` to rank what
never ran.

- **Two stretches never ran in any run:** `$80020000`–`$80023FFF` and `$80028000`–`$8002FFFF`. Some of the
  debug-overlay call sites are there, so it's gameplay code, probably the half of the game random input never got
  into. The largest uncalled routines (`$8001CA40` and `$8001CC70`, with 10 and 9 callers, none of which ran) lead
  into the same unplayed code.
- Nothing small and isolated stood out the way the warning screen did.

**What the never-run code is.** Listing the file names and strings each routine builds with `lui`/`addiu` settles
it. The runs loaded `\VRAM1\LE1MISC.VRM` and `MAINTITL.VRM` but never `\VRAM3\LE2MISC.VRM`, so they only ever played
Lethal Enforcers 1. What never ran is the rest of the front end of both games, plus LE2's gameplay:

| Never ran | Loads or prints |
|-----------|-----------------|
| `$8001918C`, `$800191BC` | `OPTIONS2.VRM`, `OPTIONS1.VRM` |
| `$8001C6F4`, `$80024170`–`$80024FE0` | `INTRSHRG.VRM`, `INTRO1.VRM`, `INTRO21`–`INTRO28.VRM` |
| `$8001EFE4`, `$8002008C` | `ENDLE1.VRM`, `ENDLE2.VRM` (the two endings) |
| `$8002058C`–`$80021E14` | `SELECT2.VRM`, `SELECT1.VRM`, "STAGE SELECT", "SHOOT TO SELECT" |
| `$8002390C` | `TITLE1.VRM` |
| `$80026FB0` | `LE2MISC.VRM` |
| `$800298C8`–`$80029E90` | the pause menu: "GAME PAUSED", "Quit Game?", "Yes" |
| `$8002ECA8` | "YOU CAN'T SHOOT 'TIL WE DRAW" (LE2's quick-draw duels) |
| `$80042224` | `HOFLE1.VRM` (`HOFLE2.VRM` did load) |

So the two big stretches are menus, endings and LE2, not hidden code. ○

BizHawk's PlayStation core can't do this: it doesn't fire Lua memory hooks at all (checked on execute and write).

## Not done

- No Europe disc to check whether it calls the warning screen.
- **Code coverage** is partial: the runs only played LE1, so LE2's gameplay, both endings and the menus are
  unexercised. A run that picks LE2 and plays on would fill them in.
