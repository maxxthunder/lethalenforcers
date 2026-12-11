# Changelog

Changes to the [codes page](tools/codes.html), the [research notes](docs/) and this repo's front page. The version is
shown at the bottom of the codes page. **Codes page** is what visitors see; **Notes** are the research notes;
**Tools** are the scripts in `tools/`; **README** is the front page.

## 1.22.0 (2026-12-11)
- **Codes page:** two new stories. "The same game on a disc" compares the Sega CD and cartridge stage scripts of
  both games; "The developers' tools in Gun Fighters" covers the LE2 arcade debug screens, debug switch, pause,
  section skip and title switch. The LE2 arcade debug cards link to it. Stories get a "How we checked" box.

## 1.21.1 (2026-12-10)
- **Notes:** LE1 Genesis unused frames: the count is 17, not 19 (the table always listed 17 blocks; the heading and
  summary had it wrong since 1.7.0).
- **Tools:** `tools/stories/README.md`, how to add a story; `check_site.py` also checks the stories' links to
  headings in the notes (the unused-frames story pointed at the old heading).

## 1.21.0 (2026-12-10)
- **Codes page:** a light theme (follows the system, or the corner button); a picture viewer with previous/next,
  arrow keys and a compare slider for screens that line up (lethalenux vs lethalenua stats page, the US level
  select vs the Japanese Street mode, the OBJ vs BG1 test); a sound room with the LE1 arcade's two unused songs,
  the LE2 arcade's dropped voice `$0371` beside the four it was picked with, and the Super Nintendo's unused jingle;
  four stories (the PlayStation source archive, the January build, what ends Gun Fighters, the Genesis frames the
  animations skip), linked from the page and from their cards; pictures load as WebP.
- **Notes:** LE1 arcade songs `$CA` and `$CB` and LE2 arcade voice `$0371` recorded in MAME; `$0371` is a recording
  of its own. A Genesis sample swap on the Options screen noted as another dead end.
- **Tools:** `tools/tests/arcade_unused_songs.lua`, `le2_arcade_voice_0371.lua`, `snes_unused_jingle.lua`;
  `tools/webp.py`, `tools/check_site.py` (pictures, sounds, story links, and every card's link to a heading in the
  notes); CI on Node 24 with current actions, and it publishes the stories and sounds.

## 1.20.0 (2026-12-05)
- **Notes:** LE1 Genesis: the unused frames of five more characters (groups A, B, D, E and F) shown in game; with
  the man in the suit, every character's unused frames have now been on screen (only the explosion's fireball
  hasn't). Super Nintendo: events `$0A` and `$12` reached in play and shown: mission 5's helicopter entrance and
  mission 3's baggage-cart window.
- **Tools:** `tools/tests/genesis_unused_frames.lua`; `snes_events.lua` gains invincibility, the wave assist and
  control runs.

## 1.19.0 (2026-12-02)
- **Notes:** LE2 arcade: the ending reached and shown, with what decides the end of the game, why the earlier
  walk hung (the tally's countdown with no player in) and the section-0E quick-draw. The ending showed only one of
  its two credit lists.
- **Tools:** `tools/tests/le2_arcade_ending.lua`.

## 1.18.0 (2026-12-01)
- **Codes page:** Super Nintendo: infinite bullets, invincible and keep weapon for Europe and Japan, now tested.
- **Notes:** LE1 Genesis: the man in the suit's four unused frames shown in game. Sega CD vs cartridge scripts
  compared command by command; LE2's cartridge lost 5-5's post-boss scene and a 2-0 wave. LE2 arcade: the debug
  pause on Button 1 (a bit MAME doesn't map), the debug section skip, and two more debug bits; 78% of the
  background tile codes now seen, but the ending isn't reached yet. Super Nintendo: the ported codes played with
  the gun firing; where events `$0A` and `$12` come from (type `$21` fired, `$12` not reached).
- **Tools:** `tools/tests/genesis_unused_suit.lua`, `le2_arcade_button1.lua`, `le2_arcade_walk.lua`,
  `snes_codes_gun.lua`, `snes_events.lua`.

## 1.17.0 (2026-11-03)
- **Codes page:** LE1 Genesis: start on any stage and section from the title, USA and Europe. LE2 Genesis: view the
  ending. Super Nintendo: no damage for Europe and Japan. Codes already on GameHacking.org are no longer marked new
  (the LE1 master, P1 no damage and stage codes; LE2's master, stage, no damage and ammo codes), and LE2's Genesis codes
  were filed under LE1's Super Nintendo by mistake; fixed.
- **Notes:** every Europe Genesis code run in an emulator (LE1 no damage, credits, ammo; LE2 stage select, no damage,
  credits, "wait"). LE2 Genesis: the ending is script command `$0E`; reached for real (it loops back to stage 1) and
  the high-score name entry too. Super Nintendo: the known codes ported to Europe and Japan. Graphics: an attempt to
  show LE1's unused frames in game, not finished.
- **Tools:** `tools/tests/genesis_start_stage.lua`, `le2_genesis_ending.lua`, `snes_codes_regions.lua`; Europe
  options in `genesis_codes.lua` and `le2_genesis_wait_abc.lua`.

## 1.16.0 (2026-11-02)
- **Codes page:** LE2 Genesis: no damage, infinite credits and infinite ammo (Game Genie). LE1 Genesis: a ROM patch
  that gives retail's stage select back its STAGE and SECTION labels and numbers.
- **Notes:** LE1 Genesis: the beta's code compared with retail's (nothing removed beyond NO DAMAGE and the
  stage-select labels). LE2 Genesis: lives, credits and ammo addresses. LE2 arcade: the kinds play didn't show are
  mostly placed by later stages' data; the skeleton is spawned nine at a time by stage event code. Super Nintendo:
  one more dead end for event `$0A`.
- **Tools:** `tools/tests/le2_genesis_codes.lua`, `le2_genesis_ammo.lua`, `genesis_stage_select_labels.lua`.

## 1.15.0 (2026-11-02)
- **Codes page:** Genesis: new Game Genie codes. LE1: NO DAMAGE, infinite credits and infinite ammo for the retail
  carts; LE2: stage select, section select and a "wait for A+B+C" developer command. Both carts checksum their ROM at
  power-on, so each set comes with a master code (and the known LE1 stage select needs it too). LE2's two-player
  joypad mode.
- **Notes:** Genesis: why patches at power-on gave a red screen; the beta's pause toggle explained; beta and retail
  scripts identical; Genesis vs Sega CD scripts for both games (same sections; the carts blank the CD-audio
  commands); LE2's orphaned command is reachable as `$FFFF` and waits for A+B+C; every LE2 script byte is used; no
  Japanese text on the LE2 cart; LE2 coverage of every stage and section. LE2 arcade: all 67 object kinds (a skeleton
  among them), which ones the stages use, and the rough credits list traced to the ending. Super Nintendo: the
  effect object nothing spawned is the civilian "CAUTION!" banner; two cut effect kinds; event `$0A` narrowed.
  PlayStation: the never-run code is both games' menus and endings and LE2's gameplay.
- **Tools:** `tools/tests/genesis_codes.lua`, `le2_genesis_stage_select.lua`, `le2_genesis_wait_abc.lua`,
  `snes_effect_kinds.lua`, `le2_arcade_object_kinds.lua`, `le2_arcade_stages.lua`.

## 1.14.0 (2026-10-30)
- **Notes:** Super Nintendo: a second coverage pass that starts every mission and section (23,871 instructions run,
  up from 13,197); what's left is two stage events and some object kinds. LE2 arcade: the palettes are plain RGB in
  the program ROM, and the unused cowboy frame is drawn by the game in colour. Arcade background tiles decoded and
  logged (LE2 scenes are 36-tile-wide rectangles); random play doesn't reach enough stages to call any unused.
  PlayStation: MAME traces the retail disc after all, with two stretches of gameplay code no run reached.
- **Tools:** `tools/uncalled.py` takes `mips`; `tools/tests/snes_coverage_missions.lua`,
  `le2_arcade_unused_cowboy.lua`, `le2_arcade_tile_usage.lua`, `le2_arcade_tile_view.lua`.

## 1.13.0 (2026-10-29)
- **Notes:** PlayStation: the 19 January build's LE2 Bank, Saloon and Hide-Out now play. They had crashed because
  libcd caches only one sector of each directory, and the rebuilt disc's LE2 sprite folders spilled into a second.
  The Train is a stub. The uncalled anti-piracy warning runs in game, and a patch gives retail's debug overlay its
  R2 switch back.
- **Codes page:** the warning screen's GameShark code; the R2 patch and the LE2 stages added to the PlayStation
  entries.
- **Tools:** `tools/mkpsx.py` writes the XA field only on streamed files and takes `--span`;
  `tools/tests/ps1_jan19_le2.lua`, `ps1_warning_screen.lua`, `ps1_debug_r2.lua`.
- **README:** the new PlayStation finds.

## 1.12.0 (2026-10-29)
- **Notes:** code coverage sections for the LE1 Genesis, Sega CD and arcade reports and the LE2 Genesis and arcade
  reports, from MAME traces under random input. Everything sizeable that never ran is normal flow random play doesn't
  reach (endings, name entry, later stages) or code already documented (the LE2 arcade debug viewers, the PAL
  lockout). No new finds. PlayStation coverage isn't traced (MAME needs a CD-controller dump).
- **Tools:** `tools/tracecov.py`, `tools/uncalled.py`, `tools/tests/mame_coverage.lua`.
- **README:** the new tools listed.

## 1.11.0 (2026-10-28)
- **Codes page:** published like the nbajam pages: the game's logo in the header and on each game card, links to the
  research notes on GitHub, and a footer with the repo and version. `.github/workflows/checks.yml` checks the page
  and publishes it to GitHub Pages on every push to main.
- **README:** links to the hosted page.

## 1.10.0 (2026-10-28)
- **README:** the two arcade title logos, ripped from MAME.
- **Codes page:** screenshots for the Genesis stage select (now tested), the Super Nintendo credits code, the LE2
  Sega CD level select, *The Western*'s Street mode, and the Sega CD A+B+C+Start restart on both discs.
- **Notes:** the same screenshots in the Genesis, Super Nintendo and Sega CD reports.
- **Tools:** `tools/tests/genesis_stage_select.lua`, `le2_segacd_jp_street.lua`.

## 1.9.1 (2026-10-28)
- **README:** the PlayStation and unused-graphics finds summarised; the tools list now covers every script in `tools/`.
- **Notes:** cross-links between the regional, arcade, sound and per-version reports; the regional summary no longer
  says no release has region-only codes.
- **Codes page:** screenshot for the Japanese Sega CD stage select.

## 1.9.0 (2026-10-28)
- **Codes page:** PlayStation: the 19 January build, the rock-paper-scissors sheet and the high-score message.
  Sega CD: A+B+C+Start restart (US only), the Japanese stage select tested, and the Japanese LE2 disc's dead level
  select.
- **Notes:** the Japanese Mega-CD discs run with the Japanese BIOS: LE1's stage-select patch works and its
  A+B+C+Start restart is gone; *The Western* ignores the level-select code and keeps the blood code.
- **Notes:** PlayStation stage scripts compared across the source, the prototype and retail: cut highway-chase
  bikers, LE2's balcony railing, mine cart and elevator, new crane-crate gunmen and Gatling guns, and a carried-gun
  list nothing reads. LE2 in the 19 January build reaches its stage select.
- **Notes:** unused graphics in colour (Genesis), the SNES armoured car placed in the airport mission, and the
  arcade sprite census: LE1's crouching gunman, a ski-masked robber's firing frames and an orphaned 77-tile
  character; LE2's turning cowboy and debug font labels.
- **Notes:** Super Nintendo code coverage: random-input runs reach 53% of the traced code.
- **Tools:** `tools/tests/snes_coverage.lua`, `segacd_jp_reset.lua`, `le2_segacd_jp_codes.lua`.

## 1.8.0 (2026-10-28)
- **Notes:** [unused graphics](docs/graphics.md) for Super Nintendo: the graphics unpacker and load lists decoded;
  an unused 8-frame armoured-car animation (an earlier drawing of the streamed one), and Japanese gun-check text
  loaded but never shown in the USA and Europe ROMs.

## 1.7.0 (2026-10-28)
- **Notes:** the wiki drafts are gone; the reports in `docs/` and this changelog replace them.
- **README:** version badge and a link to this changelog.
- **Codes page:** the version is shown at the bottom.

## 1.6.0 (2026-10-28)
- **Notes:** PlayStation: the 19 January 1997 build from the hidden source archive boots on a rebuilt disc. Its R2
  debug overlay and L2 video-memory view work, and the 31 January prototype reaches gameplay (R1 fires on a pad).
- **Notes:** PlayStation source vs retail:
  - a rock-paper-scissors screen whose sprite sheet has a middle finger it never shows
  - the default high-score names spell "Bien le bonjour à toute la famille"
  - Arcade-only LE2 bonus stages, the demo playlist, option defaults, the pause menu, three more uncalled dump routines
- **Notes:** PlayStation unused content:
  - the LETHAL.STR movie is never played
  - the Konami logo movie is stopped 20 frames early
  - LE2 music cue `SD2_Open` and two sound samples are never used
  - the extra 16 KB in each Japanese stage file is a copy of the debug font
- **Tools:** `tools/cpe2exe.py` (CPE to PS-X EXE), `tools/mkpsx.py` (bootable raw disc builder),
  `tools/tests/ps1_jan19_build.lua`.

## 1.5.1 (2026-10-28)
- **Notes:** web check of the PlayStation and Japanese-disc finds; the already-known ones lost their ★.

## 1.5.0 (2026-10-28)
- **Codes page:** PlayStation tab with the debug overlay (GameShark `8006C1C4 0001`); the Japanese Mega-CD stage
  select patch; the LE2 Street mode entry explains the shared flag.
- **Notes:** new [PlayStation report](docs/playstation.md):
  - the source archive in `DUMMY.DA`
  - the dormant debug overlay
  - uncalled script dump, screenshot and warning-screen routines
  - USA vs Japan, and the 1997-01-31 prototype
- **Notes:** Japanese Mega-CD discs:
  - LE1 restores four stage 5-3 enemy turns, gives one frame new hit boxes and moves reset to the console button
  - *The Western*'s Street mode sets the US level-select code's flag, and the Japanese disc keeps the code but never checks it
- **README:** the new versions listed.

## 1.4.1 (2026-10-28)
- **Notes:** Super Nintendo sound program unpacked: effect `$3C` is an unused jingle and `$01` is empty.

## 1.4.0 (2026-10-28)
- **Notes:** [unused graphics](docs/graphics.md): 19 unused LE1 Genesis sprite frames (already cut in the beta) and 3
  in LE2. Arcade sound: two LE1 songs nothing plays, an unreachable sample, an emptied voice slot, and an unsent LE2
  voice. LE2 arcade Japanese subtitles seen in MAME.
- **Tools:** `tools/klz.py` (Konami LZ decoders).

## 1.3.0 (2026-10-28)
- **Codes page:** Super Nintendo debug keys.
- **Notes:** the uncalled Super Nintendo debug-key handler made live in Mesen. New
  [regional differences](docs/regions.md) and [unused sounds](docs/sound.md) reports.

## 1.2.0 (2026-10-28)
- **Notes:** Super Nintendo text decoded (`tools/snestext.py`). NIGHT VISION is normal Chemical Plant gameplay, and
  it led to an uncalled debug-key handler. The Sega CD Alt disc is the same audio shifted by 1,411 samples. LE1
  arcade `lethalenua` stats page shown; the LE2 arcade title switch found.

## 1.1.0 (2026-10-28)
- **Codes page:** every code and debug screen for both games, by version, with screenshots.

## 1.0.0 (2026-10-28)
- **Notes:** reports for every version: LE1 arcade, Super Nintendo, Genesis (with the 1993 beta) and Sega CD; LE2
  arcade, Genesis and Sega CD.
- **Tools:** text decoder, arcade disassemblers and one emulator script per find.
