"""68000/68020 (or PlayStation MIPS) code that never ran, from a coverage list (tools/tracecov.py).

  python tools/uncalled.py image base cov.txt start end [020|mips]

image is loaded at address base (mips: little-endian R3000, as on the PlayStation). Prints, largest first:
  path   a conditional branch that ran, whose taken target (or fall-through) never ran: a condition that never came up
  dead   a jsr/bsr target inside start..end that no caller ran, with two or more callers (fewer is usually a mis-decode)
Size is the never-run stretch from that address to the next address that ran.
"""
import bisect, re, sys
import capstone

TARGET = re.compile(r"(?:.*, )?\$([0-9a-f]+)(?:\.[wl])?(?:\(pc\))?")
MIPS_TARGET = re.compile(r"(?:.*, )?0x([0-9a-f]+)")


def run(data, base, seen, start, end, cpu020=False, mips=False):
    if mips:
        md = capstone.Cs(capstone.CS_ARCH_MIPS, capstone.CS_MODE_MIPS32 | capstone.CS_MODE_LITTLE_ENDIAN)
    else:
        md = capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_BIG_ENDIAN |
                         (capstone.CS_MODE_M68K_020 if cpu020 else capstone.CS_MODE_M68K_000))
    ran = sorted(seen)
    def size(a):
        k = bisect.bisect_right(ran, a)
        return (ran[k] if k < len(ran) else end) - a
    out, callers = [], {}
    for a in range(start, end, 4 if mips else 2):
        i = next(md.disasm(data[a - base:a - base + 16], a), None)
        if i is None: continue
        m, mn = (MIPS_TARGET if mips else TARGET).fullmatch(i.op_str), i.mnemonic.split(".")[0]
        if not m: continue
        t = int(m.group(1), 16)
        if not start <= t < end: continue
        if mips and mn == "jal":
            callers.setdefault(t, []).append(a)
        elif mips:
            if a in seen and mn.startswith("b") and mn not in ("b", "bal"):  # after the delay slot
                if t not in seen: out.append((size(t), "path", t, f"taken branch of {a:06X} ({mn})"))
                if a + 8 not in seen: out.append((size(a + 8), "path", a + 8, f"fall-through of {a:06X} ({mn}), always taken"))
        elif a in seen and (mn.startswith("b") and mn not in ("bra", "bsr", "btst", "bset", "bclr", "bchg") or mn.startswith("db")):
            nxt = a + i.size
            if t not in seen: out.append((size(t), "path", t, f"taken branch of {a:06X} ({i.mnemonic})"))
            if nxt not in seen: out.append((size(nxt), "path", nxt, f"fall-through of {a:06X} ({i.mnemonic}), always taken"))
        elif mn in ("jsr", "bsr"):
            callers.setdefault(t, []).append(a)
    for t, cs in callers.items():
        if t not in seen and len(cs) > 1 and not any(c in seen for c in cs):
            out.append((size(t), "dead", t, f"{len(cs)} callers, none ran: " + " ".join(f"{c:06X}" for c in cs[:6])))
    return sorted(set(out), key=lambda x: -x[0])


if __name__ == "__main__":
    img, base, cov, s, e = sys.argv[1], int(sys.argv[2], 16), sys.argv[3], int(sys.argv[4], 16), int(sys.argv[5], 16)
    seen = {int(l, 16) for l in open(cov)}
    opt = sys.argv[6] if len(sys.argv) > 6 else ""
    for n, kind, a, why in run(open(img, "rb").read(), base, seen, s, e, opt == "020", opt == "mips"):
        print(f"{kind} {a:06X} {n:6d}  {why}")
