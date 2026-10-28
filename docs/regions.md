# Regional differences: research notes

Each pair of releases was aligned with a relocation-aware matcher, which filters out code that only moved and
pointers that only shifted. What was left was disassembled. None of them censors blood. The one region-specific
code is the other way round: the Japanese *The Western* disc keeps the US level-select code's buttons but never
checks them, since it has Street mode instead. Other reports cover the rest:
- Super Nintendo: [snes.md](snes.md#-new-europe-and-japan-differences-) (an uncalled debug routine in Europe and Japan).
- Sega CD / Mega-CD: [segacd.md](segacd.md#japanese-mega-cd-disc) (LE1's later Japanese build) and
  [le2_segacd.md](le2_segacd.md#japanese-disc-the-western) (Street mode and the dead level-select code).
- PlayStation: [playstation.md](playstation.md#usa-vs-japan) (each disc carries both title screens).

✓ checked in an emulator or verified byte by byte · ○ read from the code

## Lethal Enforcers (Genesis)

**USA vs Japan**
- Start prompt: "PRESS START" (USA) vs "PUSH START" (Japan), tile string at `$2C65`. ✓
- Legal screen (`$13CF4` / `$13CDE`): "...TRADEMARK OF KONAMI, INC." vs "...OF KONAMI CO.,LTD.". ✓
- USA-only code at `$13B14` writes two extra tiles beside the title logo, almost certainly the ™ mark. ○
- Region lock (`$14926` / `$14914`): each version locks out the other's consoles, and both lock out PAL. ○

**USA vs Europe:** the same text, ™ and "PRESS START" (apart from the known MEGA DRIVE STAFF line). The rest is PAL
compensation: an extra sound-driver tick every fifth frame, ×1.2 speed constants, a new gravity table and
animation timings, and 120 → 100-frame timers. ○

## Lethal Enforcers II (Genesis), USA vs Europe

- **The US cart is ready for Japan.** Its header says "UJ", its region lock (`$7030`) only rejects PAL, so it boots on
  Japanese consoles, and it draws the ™ (`$6EE2`) only on overseas consoles (`$6E9C`). Europe always draws it and
  needs an overseas PAL console. This fits a planned Japanese cartridge release. ○
- The compressed tilemap that differs (US `$1DD99`, Europe `$1DDA1`) is the boot trademark screen. One line
  changes: "KONAMI (AMERICA),INC." in the US and "KONAMI CO.,LTD." in Europe. ✓

![US and Europe trademark screens](images/le2md_copyright_us_eu.png)

- A screen timer at `$15E50`: 400 → 280 frames. The rest is PAL. ○

## ★ Lethal Enforcers II (arcade): Japanese captions and difficulty

- **Japanese-only on-screen captions.** JAA has a routine at `$207C82` (helpers `$207B22`/`$207BB6`, data
  `$220C0A`–`$220E1E`). It takes a message ID (`$2FB`–`$317`, the voice codes) and draws kana text that zooms in,
  i.e. subtitles. EAA keeps the 13 calls, but they go to an empty stub at `$207B54` (`LINK`/`UNLK`/`RTS`), with
  no caption data left to restore; UAA has neither. **Seen in MAME:** under the attract story cards, the Japanese
  set adds 「1873年」, 「西部には」 (in the West) and 「無法者があふれた」 (overflowing with outlaws). The set also draws
  upside down by default in MAME, which fits its inverted flip switch. ✓

![The Japanese set's captions under the story cards](images/le2arc_jp_captions.png)

- **Different difficulty curves.** Dynamic rank starts at `$438` (EAA), `$5A0` (JAA) or `$384` (UAA). EAA and JAA
  step it from a stage-progress counter (`$C0002A`), with different offsets and thresholds (EAA 240…3600, JAA
  960…3600). UAA uses a fixed index. ○
- **Japan inverts two DIP switches.** SW3 STAGE SELECT is tested with the opposite branch (`$2089F2` vs `$208C92`),
  the test-mode YES/NO labels are swapped (`$2224E4` / `$2226D0`), and the SW4/SW5 mirror and flip mapping is
  reordered. The same switch positions do the opposite in Japan. ○
- **Title subtitle:** EAA draws a 10-column tile list on two layers (the *Gun Fighters* logo); JAA draws a 14×4
  block from tile `$5D60` (*The Western*). This matches the `$2201FC` title switch. ○
- **UAA operator changes:** the DIP sheet lists only SW1–3; mirror and flip move into the software options as a
  four-way VIDEO SCREEN FLIP setting. The audits also use different labels: TOTAL CREDIT and P1/P2 PLAY TIME instead
  of AVG. PLAY TIME and TOTAL P1/P2 TIME. ✓ (strings)
- About 260 bytes at `$224328` (copied to `$D96800`) differ between EAA and JAA; purpose unknown.
