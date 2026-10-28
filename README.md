# Lethal Enforcers I & II: hidden codes and debug screens

Secrets found by disassembling every version of *Lethal Enforcers* and *Lethal Enforcers II: Gun Fighters*, each one
checked in an emulator. **[All codes on one page →](tools/codes.html)** (open the file in a browser)
[![v1.7.0](https://img.shields.io/badge/version-1.7.0-c0392b)](CHANGELOG.md)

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
- **PlayStation:** a debug overlay with its switch removed (GameShark 8006C1C4 0001), and what's in the source
  archive hidden on the disc.

The short version is in [docs/README.md](docs/README.md), with one report per version beside it (addresses, code
listings, screenshots).

## Tools

- [`tools/letext.py`](tools/letext.py): text decoder for the Lethal Enforcers Genesis cartridge and Sega CD.
- [`tools/dis6309.py`](tools/dis6309.py), [`tools/dis020.py`](tools/dis020.py): arcade disassemblers (HD6309, 68EC020).
- [`tools/tests/`](tools/tests/): one emulator script per find, for the BizHawk, Mesen 2 and MAME runners in the
  [nbajam](https://github.com/maxxthunder/nbajam) repo (`tools/emu/`).

ROMs aren't included. Put your own dumps in `roms/` (ignored by git).
