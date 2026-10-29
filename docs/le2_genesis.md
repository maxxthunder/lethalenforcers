# Lethal Enforcers II: Gun Fighters (Genesis): secrets report

ROMs checked: USA and Europe (they differ in 75,088 bytes: PAL timing and the header). Text is plain ASCII. Method:
68000 disassembly, string dump, and BizHawk runs.

✓ entered in an emulator · ○ read from the game's data, not entered

## ★ New: orphaned "skip event" debug command ○

Each stage runs an event script. The interpreter (`$1F2A`) reads it per stage (`$B18A`, 1–5) and section (`$B18C`)
from `$A1F4`, and dispatches on each command word through a jump table at `$1F5A`. The handler just before that
table, at `$1F56` → `$2012`, is:

```
$2012  CMPI.B #$70,$B062   ; pad 1 holding A+B+C?
       BNE    return
       JMP    $1FE6        ; advance to the next event
```

That's a developer "skip this event while A+B+C is held" command. It sits one slot below the table, so no command
number reaches it, and nothing else references `$2012`. Holding A+B+C in BizHawk, during the attract story and
during stage 1, changed nothing (✓ that it's inactive).

## Code coverage ○

MAME debugger traces under random input ([`tools/tests/mame_coverage.lua`](../tools/tests/mame_coverage.lua)), folded with [`tools/tracecov.py`](../tools/tracecov.py) and ranked with [`tools/uncalled.py`](../tools/uncalled.py), which lists code no caller ran and branches that always went one way. Two 240-second runs of the USA cartridge from power-on ran 6,251 distinct instructions. No lives address is known
for this cartridge, so random play stayed in the first stage. The largest never-run block (`$7030`–`$9000`) starts
with the PAL lockout ([regions.md](regions.md)) and continues with object code for later scenes; nothing in it was
found to be hidden.

## Checked and found nothing

- **The Sega CD level-select code** (Up Up Down Down Left Right Left Right A B C at the title) does nothing here
  (✓). No byte or word table holds that sequence.
- **Button codes:** the only held-button check in the code is the dead one above. Every other pad read is
  menu or gameplay input.
- **Difficulty:** "SUPER HARD" is a normal fourth setting (`$D62C` wraps 0–3).
- **Title menu:** "2PLAYERS JOYPAD1 & JOYPAD2" is in the item list but didn't show with BizHawk's default port 2
  device. It probably needs a second pad; not checked.
- **Credits** (`$9D39`) use nicknames, like LE1: M. MITCH UENO, N. NOREO TAKEMOTO, K. PACO SOEDA, A. AL FUJIO,
  M. GAINSBOURG OUCHI, H. DEVI KOBAYASHI. They also have a CAST list, and SPECIAL THANKS including Old Tucson
  Studios.
