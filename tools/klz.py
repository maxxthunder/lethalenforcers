"""Konami LZ graphics decompressors for the Genesis carts. dec(): Lethal Enforcers ($1DD2 in the USA ROM, 1 KB ring
buffer). dec2(): Lethal Enforcers II ($538C, distances back into the output). Both take (rom bytes, offset past the
size word) and return (data, end offset) or None. Used to find the unused sprite frames in docs/graphics.md."""
def dec(d, p, maxout=0x20000):
    """Decompress stream at p (no header). Returns (bytes, end_offset) or None if invalid."""
    ring = bytearray(0x400); pos = 0x3df; out = bytearray(); n = len(d)
    try:
        while True:
            flags = d[p]; p += 1
            for _ in range(8):
                c = d[p]; p += 1
                if not flags & 1:
                    out.append(c); ring[pos] = c; pos = (pos + 1) & 0x3ff
                elif c < 0x80:
                    if c == 0x1f: return bytes(out), p
                    off = ((c >> 5) << 8) | d[p]; p += 1
                    for _ in range((c & 0x1f) + 3):
                        b = ring[off]; out.append(b); ring[pos] = b; pos = (pos + 1) & 0x3ff; off = (off + 1) & 0x3ff
                elif c <= 0xc0:
                    dist = c & 0xf
                    for _ in range(((c >> 4) & 3) + 2):
                        b = ring[(pos - dist) & 0x3ff]; out.append(b); ring[pos] = b; pos = (pos + 1) & 0x3ff
                else:
                    for _ in range((c & 0x3f) + 8):
                        b = d[p]; p += 1; out.append(b); ring[pos] = b; pos = (pos + 1) & 0x3ff
                flags >>= 1
                if len(out) > maxout: return None
    except IndexError:
        return None

def dec2(d, p, maxout=0x20000):
    """LE2 variant ($538C in LE2 USA): long refs are 10-bit distances back in the output, 0xC0 is a raw run."""
    out = bytearray()
    while p + 2 < len(d):
        flags = d[p]; p += 1
        for _ in range(8):
            c = d[p]; p += 1
            if not flags & 1: out.append(c)
            elif c < 0x80:
                if c == 0x1f: return bytes(out), p
                dist = ((c >> 5) << 8) | d[p]; p += 1
                for _ in range((c & 0x1f) + 3): out.append(out[-dist] if 0 < dist <= len(out) else 0)
            elif c < 0xc0:
                dist = c & 0xf
                for _ in range(((c >> 4) & 3) + 2): out.append(out[-dist] if 0 < dist <= len(out) else 0)
            else:
                n = (c & 0x3f) + 8
                if p + n > len(d): return None
                out += d[p:p + n]; p += n
            flags >>= 1
            if len(out) > maxout: return None
