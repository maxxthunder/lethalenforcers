# Lethal Enforcers II: Gun Fighters (Sega CD): secrets report

Discs checked: USA (data track 6,312 sectors) and Japan ([below](#japanese-disc-the-western)). The title program is `DEMO1.BIN` and the game is `SUBCODE.BIN`; both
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

![The US title, and the STAGE SELECT that code 1 opens at the start of a game](images/le2cd_level_select.png)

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

## Japanese disc: The Western

Compared with the Japanese Mega-CD release by byte diff and relocation-aware alignment. Only `DEMO1.BIN`,
`SUBCODE.BIN`, `ENDING.BIN` and the system area differ; every `DATA`, `BONUS`, `PCM` and `DEMO2` file is identical,
so graphics, stages and voices are the same. The Japanese build is five days newer (header date 09111994 vs
09061994). Run in BizHawk with the Japanese Mega-CD BIOS (v1.00s); its Start button opens the CD player, and A
then Start boots the disc. ✓ seen in an emulator or verified byte by byte · ○ read from the code

- **The level-select code is Street mode in disguise.** That Street mode's stage select became the US cheat code is
  already known; what's new (★) is the shared flag. Japan's GAME MODE menu offers PRACTICE, ARCADE and STREET
  (tables at `$22AF0`/`$22AFC`). Choosing STREET sets **`$B916` = 1**, the same flag the US code 1 sets, and the game
  reads it with the same code in both versions (`SUBCODE` `$101E`, `$3FF8`/`$3FFC`; `ENDING` `$666C`) to replace the
  stage order with a stage select. ✓ (tables) / ○ (flow)
- **★ Code 1 is dead in Japan.** The Up Up Down Down Left Right Left Right A B C table is still there (`$21732`), but
  nothing points to it; the checker (`$216FC`) only tests the blood code. In BizHawk, 40 tries of the code
  through the intro and title never set `$B916`, while the blood code took on the 22nd try; on the US disc the same
  script sets both. ✓ Test: [`tools/tests/le2_segacd_jp_codes.lua`](../tools/tests/le2_segacd_jp_codes.lua)


![The Japanese title, and STREET in its GAME MODE option (it cycles ARCADE, STREET, PRACTICE)](images/le2cd_jp_street_mode.png)

- **Blood code: the same** buttons, flag `$B918` and input buffer `$9462` (table at `$21742`). ✓
- **★ Each disc keeps the other region's title graphics.** US loads tiles from `$23BE8`/`$2501C` and Japan from
  `$26352`/`$27A6A`; the data is the same, so the US disc carries the Japanese set unused (`$263BE`/`$27AD6`) and
  Japan carries the US set (`$23B7C`/`$24FB0`). ✓ Which set shows which logo wasn't seen on screen.
- **Title differences:** the US title adds a sprite object (data `$217E0`, likely the "Gun Fighters" part of the
  logo); Japan never spawns it, though its data is still there (`$21752`). The title plays sound `$1E` in the US and
  `$1F` in Japan, probably the announcer reading the title. ○
- **Two bug fixes in Japan:** a negative HP is clamped to 0 before drawing a meter, for the boss (`SUBCODE` `$1B24`)
  and at `$7820` (US `$781C`). In the US, overkill damage may draw a garbage meter. ○ Not reproduced.
- **Labels:** the ending reads "GUN FIGHTERS" in the US and "THE WESTERN" in Japan (`ENDING` `$692E`); staff credits
  are identical. Serials T-95025 (US) and T-95034 (Japan). ✓
- No censorship difference: neither shows blood by default, and both have the same blood code and data. ✓

## Checked and found nothing

- **Other codes:** there are only the two sequences. `$B916` is also read by the game (`SUBCODE` `$101E`,
  `$3FF8`) and the ending (`ENDING.BIN` `$666C`) for the level select.
- **Sound check** has CD DA PLAY, PCM PLAY, FM PLAY and PCM LOAD rows, all normal options.

## Not done

- No Europe disc to compare.
