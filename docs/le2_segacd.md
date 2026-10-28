# Lethal Enforcers II: Gun Fighters (Sega CD): secrets report

Disc checked: USA (data track 6,312 sectors). The title program is `DEMO1.BIN` and the game is `SUBCODE.BIN`; both
run on the sub CPU from PRG-RAM (`DEMO1` at `$20000`, `SUBCODE` at `$0`), as in LE1's CD version. Method: data track
extracted with the CHD reader, string dump, 68000 disassembly, and BizHawk runs.

✓ entered in an emulator · ○ read from the game's data, not entered

## Title-screen codes

`DEMO1.BIN` keeps two button sequences side by side, at `$217C0` and `$217D0`, each zero-padded to 16 bytes. While
the title is up, every pad press goes into a 16-byte buffer (`$9462`, count `$9460`). When the buffer is full, the
next press clears it instead of being recorded. The checker at `$21756` compares all 16 bytes, so a code only
works if it's the first thing typed after the buffer is empty.

| # | Buttons | Sets | Status |
|---|---------|------|--------|
| 1 | Up Up Down Down Left Right Left Right A B C | `$B916` | ✓ known ([Sega Retro](https://segaretro.org/Lethal_Enforcers_II:_Gun_Fighters/Hidden_content)): level select |
| 2 | A C B B Up Up Up Left Left A B C C | `$B918` | ✓ known ([Sega Retro](https://segaretro.org/Lethal_Enforcers_II:_Gun_Fighters/Hidden_content)): blood mode |

Both play a confirmation sound (`$14` and `$1C`). Test:
[`tools/tests/le2_segacd_codes.lua`](../tools/tests/le2_segacd_codes.lua). The flag set at about frame 4,900 of a
cold boot, once the title was up.

### Code 2 is a blood mode ✓

With code 2 entered, every hit on a person leaves a **red blood splat** where the shot landed. The console version
otherwise has no blood; the arcade game has a VIOLENT MODE operator setting for the same thing.

![Same frames, hits on the left outlaw: with code 2 (top) and without (bottom)](images/le2cd_code2_blood.png)

How it works: `$B918` is read in one place, the game program's hit handler (`SUBCODE.BIN` `$D688`). If the flag is
set and the target isn't flagged (bit 5 of byte 4), it looks the target's kind up in a table at `$1CE70`
(24-byte entries). When that entry's byte `$13` is nonzero (most people kinds), it spawns an object of kind
**`$15B`**, the blood splat, at the hit point.

Test: [`tools/tests/le2_segacd_code2_blood.lua`](../tools/tests/le2_segacd_code2_blood.lua). It enters the code,
starts a 1P joypad game and auto-aims. P1's crosshair is the object at `$98B0` (X `$98BA`, Y `$98BE`, screen
pixels); targets are the object list at `$9A30`–`$A990`, `$60` bytes each, with kind at +0, X +`$A`, Y +`$E`
(feet) and HP +`$1E`. In joypad mode **A fires** and C reloads. With the code, a `$15B` object appeared on each of
the first four hits (frames 9, 17, 25, 33). The control run, with the same shots, had none.

The code is already on Sega Retro's hidden content page (same buttons, "Enable blood"). What's new here is how it
works and where its flag lives.

## ★ New: Street mode text on the US disc ○

Street mode is known as a Japan-only feature. The US `DEMO1.BIN` still has its strings ("STREET" at `$22BA0`,
" STREET MODE " at `$22BC6`), next to ARCADE and PRACTICE. The GAME MODE tables only point at the other two
(`$22B64` = PRACTICE, ARCADE; `$22B6C` = PRACTICE MODE, ARCADE MODE), so nothing in the US version can show them.
Code 1's level select is what replaced Street mode's stage select.

## Checked and found nothing

- **Other codes:** there are only the two sequences. `$B916` is also read by the game (`SUBCODE` `$101E`,
  `$3FF8`) and the ending (`ENDING.BIN` `$666C`) for the level select.
- **Sound check** has CD DA PLAY, PCM PLAY, FM PLAY and PCM LOAD rows, all normal options.

## Not done

- No Japan or Europe disc to compare.
