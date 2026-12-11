# Lethal Enforcers I & II: hidden codes and debug screens

Secrets found by disassembling every version of *Lethal Enforcers* and *Lethal Enforcers II: Gun Fighters*, each one
checked in an emulator.

**[Secret codes →](https://maxxthunder.github.io/lethalenforcers/)** &nbsp;[![v1.22.0](https://img.shields.io/badge/version-1.22.0-c0392b)](CHANGELOG.md)

<p align="center">
  <img src="docs/images/logo_le1_arcade.png" alt="Lethal Enforcers" height="120">
  <img src="docs/images/logo_le2_arcade.png" alt="Lethal Enforcers II: Gun Fighters" height="120">
</p>

- **Lethal Enforcers:** arcade (all nine revisions), Super Nintendo, Genesis (with the 1993-08-13 beta), Sega CD (USA and Japan).
- **Lethal Enforcers II:** arcade (EAA, UAA, JAA), Genesis, Sega CD (USA and Japan).
- **Lethal Enforcers I & II (PlayStation):** USA, Japan (*Deluxe Pack*) and the 1997-01-31 prototype.

## What's new here

- **Super Nintendo:** a section select on the Stage Select screen, a pause code that stops civilian shots costing
  lives, and a third hidden debug screen (Game Genie FF62-1F04).
- **Genesis beta:** a NO DAMAGE toggle on the title menu, removed from the retail cartridges.
- **Sega CD:** the hidden stage select still has its STAGE/SECTION labels, and works once enabled.
- **Arcade:** an uncalled developer stats page in the two earliest sets.
- **Lethal Enforcers II arcade:** three developer tools nothing can reach (character viewer, object editor, object
  viewer) and build switches for a debug mode.
- **Lethal Enforcers II Genesis:** an orphaned "skip event" debug command.
- **Lethal Enforcers II Sega CD:** unused Street mode text on the US disc, how the blood code works, and proof the
  level-select code sets the same flag as Street mode.
- **Japanese Sega CD discs:** LE1's restores enemy behaviour the US disc lost; LE2's drops the level-select code.
- **PlayStation:** a debug overlay with its switch removed (GameShark 8006C1C4 0001), and a patch that gives it R2
  back; the uncalled anti-piracy warning, shown in game (GameShark 80026D10 9A31 + 80026D12 0C00); the source
  archive hidden on the disc, whose 19 January 1997 build boots with its R2 debug and L2 video-memory keys and now
  plays its early LE2 Bank, Saloon and Hide-Out; cut content such as a
  rock-paper-scissors screen and a French message in the default high scores; and the stage-script changes between
  the source, the prototype and the release.
- **Unused graphics** on Genesis, Super Nintendo and arcade, including a whole armoured-car animation on the Super
  Nintendo and a coated gangster in the LE1 arcade ROMs with no frames at all.

The codes page also works offline: open [`tools/codes.html`](tools/codes.html) in a browser (it needs `docs/images/` and
`docs/audio/` beside it). It has a light and dark theme, a picture viewer that can lay one version's screen over
another's, a sound room of unused sounds, and [stories](tools/stories/) that write up the bigger finds. The short version is in [docs/README.md](docs/README.md), with one report per version beside it (addresses, code
listings, screenshots).

## Tools

- [`tools/codes.html`](tools/codes.html): the codes page; [`tools/stories/`](tools/stories/): its stories.
- [`tools/webp.py`](tools/webp.py): WebP copies of `docs/images/*.png` for the page (run after adding a picture).
- [`tools/check_site.py`](tools/check_site.py): checks the page's and stories' pictures, sounds and links to the notes (run in CI).
- [`tools/letext.py`](tools/letext.py): text decoder for the Lethal Enforcers Genesis cartridge and Sega CD.
- [`tools/snestext.py`](tools/snestext.py): text decoder for the Super Nintendo version.
- [`tools/klz.py`](tools/klz.py): Konami LZ graphics decoders for both Genesis cartridges.
- [`tools/dis6309.py`](tools/dis6309.py), [`tools/dis020.py`](tools/dis020.py): arcade disassemblers (HD6309, 68EC020).
- [`tools/cpe2exe.py`](tools/cpe2exe.py): converts an SN Systems `.CPE` build to a PlayStation executable.
- [`tools/mkpsx.py`](tools/mkpsx.py): builds a bootable raw PlayStation disc image from folders and raw sector runs
  (used to boot the 19 January 1997 build).
- [`tools/tracecov.py`](tools/tracecov.py), [`tools/uncalled.py`](tools/uncalled.py): code coverage from MAME debugger
  traces, and the 68000/68020 code it never ran (driven by `tools/tests/mame_coverage.lua`).
- [`tools/tests/`](tools/tests/): one emulator script per find, for the BizHawk, Mesen 2 and MAME runners in the
  [nbajam](https://github.com/maxxthunder/nbajam) repo (`tools/emu/`).

ROMs aren't included. Put your own dumps in `roms/` (ignored by git).
