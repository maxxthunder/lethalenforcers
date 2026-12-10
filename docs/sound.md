# Unused sounds: research notes

Every sound ID the game code asks for (immediates, lookup tables, enemy action scripts, stage scripts, voice queues
and variables played later), compared with each game's sound table. Mostly ○: read from the code. The few that were played back in an
emulator are marked ✓, and are in the [codes page's](../tools/codes.html) sound room.

## Lethal Enforcers (Genesis)

The request routine is `JSR $84000` (→ `$84042`), with the ID in d0; `$F1`–`$FF` are commands. The table at
`$879B4` has 8-byte entries:

| IDs | What they are |
|-----|---------------|
| `$01`–`$63` | Samples (PCM), routed to player-1 or player-2 channels by byte 7 |
| `$64`–`$7E` | Sound effects |
| `$7F`–`$93` | Music |

The Options sound test (`$3B58`) plays BGM 0–`$14` (as +`$7F`, all music) and SE 0–`$62` (as +`$1C`). So
**`$01`–`$1B` can't be picked in the sound test.**

- **★ Never requested and not in the sound test: `$02`–`$1B`.** They're low-priority samples. `$02`–`$15` are 20
  short clips of 2–4 KB each (`$08` is the same data as `$05`); `$16`–`$1B` are player-channel copies of `$04`–`$06`.
- **★ Only playable through the sound test:** `$5E`, `$5F`, `$60`, `$61`. These are long, top-priority samples
  (21–29 KB) at `$168000`, `$138000`, `$148000` and `$158000`, the best candidates for unused voice clips. Also
  `$38` and `$62` (shorter samples) and effects `$6D` and `$79`.
- All 21 music tracks are used. The 1993-08-13 beta has the same table, shifted by `$10`.

## Lethal Enforcers (Super Nintendo)

Effects go through `JSL $808422`. Music goes through `$80ABED` (table `$83943E`, 23 tracks), and voices through
`$80AC4C` (table `$83949A`, 69 clips). The hidden Sound Check Mode lists 23 BGM, 69 voices and 47 effects by name.

- All 23 music tracks and all 69 voices are used.
- **Effect `$34` "SIREN":** only reachable from the Sound Check Mode.
- **Effect `$01`:** an empty placeholder. Its data (`EA E1 FF`) sets the tempo and ends, and playing it gives
  digital silence. ✓
- **★ Effect `$3C` is unused:** a short (about 0.5 s) three-channel synth jingle, at top priority, on an instrument
  (`$09`) nothing else uses. It isn't in the sound check's 47-effect list, and no `JSL $808422` call loads it.
  Recorded by queuing it in BizHawk (written to the effect queue at `$4200`, tail `$60`). ✓ (plays) / ○ (unused:
  table-driven calls weren't traced). It's in the [codes page's](../tools/codes.html) sound room. Test:
  [`tools/tests/snes_unused_jingle.lua`](../tools/tests/snes_unused_jingle.lua). Effect `$34` queued the same way
  stayed silent, so it wasn't recorded.
- Effect `$17` isn't in the sound check either and has no direct call; it may come from a table. Not traced.

**The sound program, unpacked.** The 65816 uploads it with Konami's handshake (`$80AEAE`–`$80AF6A`) from a list at file
`$195AB`:
- **Driver:** LZ-packed at file `$1C0000`, unpacking to ARAM `$0200`–`$3000`. It's the same 1 KB-window LZ family
  as the Genesis graphics; the unpacker is at `$80AFE5`.
- **Shared samples:** stored raw at file `$1C8000`, loaded to ARAM `$5000`.
- **Music:** packed per track (table `$83943E`), loaded to ARAM `$3000`.
- **Per-song sample sets:** four of them (table `$839432`).

In the driver, the effect table is at ARAM `$074E` (effects `$01`–`$3C`, music `$3D`–`$53`) and the sample directory
at `$0400` (40 entries). Every sample is used, and all 23 songs are used.

Side note: the sound check loads sample set 0 for nearly every track, but tracks 7, 9, 18 and 22 expect other sets,
so they may play with the wrong instruments there. Not checked by ear.

## Lethal Enforcers II (Genesis)

The same sound driver as LE1. The request routine is `JSR $30700` (→ `$30852`) and the table is at `$343F8`
(samples `$01`–`$6E`, effects `$6F`–`$99`, music `$9A`–`$AF`). Its sound check covers every ID from `$02` to `$AF`,
so everything below is "sound check only".

- **Never requested in play:**
  - `$02`–`$20`: the same family as LE1's `$02`–`$1B`. `$02`–`$16` are 21 short clips; `$17`–`$20` are
    player-channel copies. A lookup in the enemy action code (`$34FA`) still has entries for `$18`, `$1B`, `$1D` and
    `$1E`, but no enemy script uses them, so they look like clips enemy scripts once played.
  - `$25` (the same sample as `$23`, at higher priority).
  - `$2F` and `$31` (variants of `$30`).
  - `$4B` and `$4C` (copies of `$4A`).
  - Effects `$7E` and `$81`.
- All 22 music tracks are used.

## Lethal Enforcers (arcade)

The main CPU queues (command, parameter) pairs in a ring at `$2104`–`$213F` and sends them through `$48C6`. The Z80
sound program (`191a02.f4`) dispatches at `$05F2`:

| Commands | Table | Notes |
|----------|-------|-------|
| `$01`–`$BF` | `$39E4` | Effects and voices; 60 of 192 slots point at an empty record |
| `$C0`–`$E2` | `$380B` | Music, 35 entries; many are aliases |
| `$F0`–`$FF` | | Control commands |

- **★ Two songs nothing plays:** commands `$CA` (`$3995`) and `$CB` (`$39A8`) are distinct tracks that no immediate
  or table in the main program sends. ○ Medium-high confidence.
  - **✓ Both play.** Recorded in MAME (`lethalen`) by putting `CA 00` or `CB 00` into the main CPU's sound ring
    (write pointer `$2100`) at frame 200, then, once the sender (`STD $48C6` at `$8975`) had passed it on, stopping the sender
    (`BEQ` at file `$3896A` → `BRA`) so nothing else was sent. `$CA` is a quiet piece of about 7 seconds, `$CB` about
    2 seconds. Those are the songs' own lengths: between frames 350 and 980 the game sends nothing anyway, and its
    own attract song `$C3`, in an untouched run, also stops by itself after about 8 seconds (frames 980–1460), as it
    does when queued this way. Both are in the [codes page's](../tools/codes.html) sound room. Test:
    [`tools/tests/arcade_unused_songs.lua`](../tools/tests/arcade_unused_songs.lua).
- **★ A sample nothing can play:** instrument block `$2A16` points at about 6 KB of ADPCM in `191a03`
  (`$163401`–`$164B98`), but no command record uses that block. ○ High confidence; not listened to.
- **A removed voice line:** the main program still sends command `$87` (table `$E5A4`), but the Z80's slot for it is
  the empty record. ○
- Some effect and voice commands weren't seen in the code or in two MAME runs (for example `$08`, `$15`, `$32`,
  `$3C`). Many voices are picked from tables not fully decoded, so that list is an upper bound, not a finding.

## Lethal Enforcers II (arcade)

Commands are `type << 8 | number`, queued by `$20B25E`/`$20B296`/`$20B2FE`/`$20B33C` and dispatched by the 68000 sound
program at `$1A6A`. Its table at `$6192` has four per-type lists: music (`$6366`, 32 slots), effects (`$7220`, 173),
voices (`$83F2`, 161) and one other (`$867A`).

- **Voice `$0371`** is the only defined command whose ID appears nowhere in the main program. Its neighbours
  `$0370`, `$0372`, `$0373` and `$0378` form a random-pick table (`$220668`, four entries chosen by `$C00008 & 3`),
  so `$0371` looks like a dropped alternative line. ○ Medium confidence.
  - **✓ It plays, and it's its own recording.** In MAME (`le2`), a (command, `08`) entry put into the sound queue
    (write pointer `$C0002E`, 4-byte entries from `$C00036`) at frame 600, with the pointer held there afterwards,
    plays about 1.7 seconds of voice; a control run with nothing queued is silent. Its waveform matches none of the
    four it sits among, even allowing for an offset and a playback rate from 0.7× to 1.44× (best correlation
    0.10–0.12 with each, against 1.0 for the clip with itself), so it isn't a copy of one of them. All five are in
    the [codes page's](../tools/codes.html) sound room. Test:
    [`tools/tests/le2_arcade_voice_0371.lua`](../tools/tests/le2_arcade_voice_0371.lua).
- Many commands are sent through registers or tables, so a full used/unused split wasn't possible.

## Lethal Enforcers I & II (PlayStation)

See [playstation.md](playstation.md#unused-files-and-sounds-on-the-retail-discs): an LE2 music cue (`SD2_Open`)
nothing plays, two samples no cue reaches, blanked cues in the LE2 boss banks, and a cue pointing at a tone that
doesn't exist.

## Not done

- Listening to the candidates. Raw dumps of LE1 Genesis `$5E`–`$61` treated as 8-bit PCM don't centre on 128, so
  the samples may be compressed. Swapping the title music request (`$A6F7`, `$7F`) for each of them in BizHawk
  silenced the title but played nothing, so they probably need the in-game sample channels set up. Swapping the
  Options menu's cursor sound (`$7D`) for `$5E` gave only a menu-length blip. The sound test is the next thing to
  try.
- The Sega CD PCM files weren't examined.
