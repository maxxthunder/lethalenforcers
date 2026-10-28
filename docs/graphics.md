# Unused graphics (Genesis): research notes

Both Genesis cartridges pack their sprite graphics with the same Konami LZ format, decoded in
[`tools/klz.py`](../tools/klz.py). Each block starts with a size word, then flag bytes read low bit first. The commands
are: literal; `$00`–`$7F` long copy (`$1F` ends the block); `$80`–`$BF` short copy; and a raw run above that.
Lethal Enforcers' decoder (`$1DD2`) copies from a 1 KB ring buffer; LE2's (`$538C`) copies back into the output.

Every offset in each ROM was tried, and blocks whose output matches their size header were kept: 2,157 in LE1 and
1,917 in LE2. A block counts as used if anything points at it: an absolute pointer, a PC-relative `LEA`, LE1's
per-section background tables (from `$1B86`) or LE2's 10-byte record headers. Frames are laid out with the games' own
8-byte sprite mappings, in grey (no palette).

○ read from the data: no script or code points at these. The layouts of LE1 groups C, E and G and of the LE2 frames
were matched by tile count.

## ★ Lethal Enforcers: 19 unused sprite frames

The 1993-08-13 beta's graphics are byte-identical to the final from `$14A86` on, and both use the same blocks.
So these frames were already cut in the beta.

| Group | Unused blocks | What the animation script does instead |
|-------|---------------|----------------------------------------|
| A | `$10A690`, `$10A878` (in-between frames of a figure) | script `$7B08E` jumps from `$10A48E` to `$10AA76` |
| B | `$113CAE`, `$113E4C`, `$113FF2`, `$1142EC` (arms-raised poses) | script `$7B9CA` shows `$113B34` three times instead |
| C | `$11A9CE` (a white cloud or smoke shape) | none |
| D | `$138E08` (crouching runner) | script `$7CA48` goes from `$138BF2` to `$1390BE` |
| E | `$148232`, `$148518`, `$1487C0` (full-body gunman, arms spreading) | script `$7F196` goes from `$1480CE` to `$148A4A` |
| F | `$1589D4`, `$159514` (motorcycle frames) | script `$7CEE8` alternates only `$15841C` and `$158F66` |
| G | `$16B858`, `$16BA76`, `$16BC7E`, `$16BE9A` (man in a suit gesturing: a whole 4-frame animation) | script `$80CBA` jumps from `$16B66E` to `$16C0A4` |

![Unused frames (yellow boxes) beside the used frames around them](images/le1md_unused_frames.png)

`$12BB44` is unreferenced too, but it's blank.

## ★ Lethal Enforcers II: 3 unused sprite frames

- `$1549DE`: a cowboy drawing his gun (115 tiles, mapping `$1EFD6`), between the used `$15475E` and `$154EEE`.
- `$16DF88` and `$17183C`: the same falling pose at two sizes. Each is the last frame of a shot-down animation, right
  after the frames its script uses (`$16DB68`, `$171580`).

![Unused frames (yellow boxes) beside the used frames around them](images/le2md_unused_frames.png)

## Not done

- Real palettes (no CRAM capture); the LE2 Europe ROM; any uncompressed graphics outside these blocks.
- Super Nintendo graphics, and the arcade tile ROMs.
