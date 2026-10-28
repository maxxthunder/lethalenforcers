"""Lethal Enforcers (Super Nintendo) text: 0-9 = $40-$49, A-F = $4A-$4F, G-Z = $60-$73.
Usage: python tools/snestext.py rom.sfc [minlen]  -> every run that decodes to text, with its SNES address."""
import sys, re
T = {0x40 + i: str(i) for i in range(10)}
T.update({0x4a + i: 'ABCDEF'[i] for i in range(6)})
T.update({0x60 + i: chr(ord('G') + i) for i in range(20)})
SEP = {0x00: ' ', 0xfe: '|', 0x3e: ' ', 0x58: '.', 0x59: ',', 0x5a: '!', 0x5b: '?', 0x5c: "'", 0x5d: '-'}
d = open(sys.argv[1], 'rb').read(); mn = int(sys.argv[2]) if len(sys.argv) > 2 else 5
i = 0
while i < len(d):
    j = i; s = ''
    while j < len(d) and (d[j] in T or (d[j] in SEP and s)):
        s += T.get(d[j], SEP.get(d[j])); j += 1
    letters = sum(c.isalpha() for c in s)
    if letters >= mn and re.search('[AEIOUY]', s) and re.search('[G-Z]', s):
        a = 0x800000 + ((i >> 15) << 16) + 0x8000 + (i & 0x7fff)
        print('%06x %s' % (a, s.strip()))
    i = j + 1 if j > i else i + 1
