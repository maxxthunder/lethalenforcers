"""mkpsx.py out.bin sysarea.img exe [isodir=hostdir]... [raw:isopath=img:lba:count:form2]...
Build a raw (2352) PlayStation mode-2 disc: system area copied from sysarea.img, PSX.EXE + SYSTEM.CNF,
host directories mapped to ISO dirs (form 1), and raw sector runs copied from other images (XA/STR).
Writes out.bin and out.cue.
--span lets directory records run across sector boundaries (not ISO 9660), for a libcd patched to read a
directory's sectors into one buffer (see docs/playstation.md)."""
import sys, os, struct

# --- EDC / ECC (mode 2 form 1) ---
EDC = [0] * 256; EF = [0] * 256; EB = [0] * 256
for i in range(256):
    e = i
    for _ in range(8): e = (e >> 1) ^ (0xD8018001 if e & 1 else 0)
    EDC[i] = e; j = ((i << 1) ^ (0x11D if i & 0x80 else 0)) & 0xFF; EF[i] = j; EB[i ^ j] = i

def edc(b):
    e = 0
    for x in b: e = EDC[(e ^ x) & 0xFF] ^ (e >> 8)
    return e

def ecc_pq(s, major_count, minor_count, major_mult, minor_inc, off):
    size = major_count * minor_count
    for major in range(major_count):
        index = (major >> 1) * major_mult + (major & 1); a = b = 0
        for minor in range(minor_count):
            t = s[12 + index]; index += minor_inc
            if index >= size: index -= size
            a ^= t; b ^= t; a = EF[a]
        a = EB[EF[a] ^ b]
        s[off + major] = a; s[off + major + major_count] = a ^ b

def bcd(n): return (n // 10) * 16 + n % 10

def msf(lba):
    f = lba + 150
    return bytes([bcd(f // 4500), bcd(f // 75 % 60), bcd(f % 75)])

def form1(lba, data, sub=b'\0\0\x08\0'):
    s = bytearray(2352); s[1:11] = b'\xff' * 10
    s[12:15] = msf(lba); s[15] = 2
    s[16:20] = sub; s[20:24] = sub; s[24:24 + len(data)] = data
    struct.pack_into('<I', s, 2072, edc(s[16:2072]))
    hdr = bytes(s[12:16]); s[12:16] = b'\0\0\0\0'
    ecc_pq(s, 86, 24, 2, 86, 2076); ecc_pq(s, 52, 43, 86, 88, 2248)
    s[12:16] = hdr
    return bytes(s)

SPAN = '--span' in sys.argv
if SPAN: sys.argv.remove('--span')
out, sysimg, exe = sys.argv[1], sys.argv[2], open(sys.argv[3], 'rb').read()
dirs = {'': {}}

def add(path, entry):
    parts = path.split('/'); d = ''
    for p in parts[:-1]:
        nd = (d + '/' + p) if d else p
        if nd not in dirs: dirs[nd] = {}; dirs[d][p] = {'dir': nd}
        d = nd
    dirs[d][parts[-1]] = entry

add('SYSTEM.CNF', {'data': b'BOOT = cdrom:\\PSX.EXE;1\r\nTCB = 4\r\nEVENT = 10\r\nSTACK = 801FFFF0\r\n'})
add('PSX.EXE', {'data': exe})
for a in sys.argv[4:]:
    if a.startswith('raw:'):
        p, spec = a[4:].split('=', 1); img, l, c, f2 = spec.rsplit(':', 3)
        add(p, {'raw': (img, int(l), int(c)), 'form2': f2 == '1'})
    else:
        p, host = a.split('=', 1)
        for r, ds, fs in os.walk(host):
            ds[:] = [x for x in ds if x.upper() != 'BACKUP']
            for fn in fs:
                if len(fn.split('.')[0]) > 8: continue
                rel = os.path.relpath(os.path.join(r, fn), host).replace(os.sep, '/').upper()
                add((p + '/' if p else '') + rel, {'host': os.path.join(r, fn)})

order = sorted(dirs, key=lambda d: (d.count('/') + 1 if d else 0, d))
PT = 18; lba = 22   # L path table 18 (+copy 19), M path table 20 (+copy 21)

def recsize(name, isdir, form2=False):
    n = 33 + len(name) + (0 if isdir else 2); n += n & 1
    return n + (14 if form2 else 0)

def dsize(d):
    used = 0
    for r in [recsize('\0', True)] * 2 + [recsize(nm, 'dir' in e, e.get('form2')) for nm, e in sorted(dirs[d].items())]:
        if not SPAN and used % 2048 + r > 2048: used += 2048 - used % 2048
        used += r
    return (used + 2047) // 2048 * 2048

dl = {}
for d in order: dl[d] = lba; lba += dsize(d) // 2048
for d in order:
    for name, e in sorted(dirs[d].items()):
        if 'dir' in e: continue
        if 'raw' in e: e['lba'] = lba; e['size'] = e['raw'][2] * 2048; lba += e['raw'][2]
        else:
            data = e.get('data') or open(e['host'], 'rb').read(); e['data'] = data
            e['lba'] = lba; e['size'] = len(data); lba += max(1, (len(data) + 2047) // 2048)
total = lba

def rec(name, l, size, isdir, form2=False):
    nb = name if isinstance(name, bytes) else name.encode() + (b'' if isdir else b';1')
    n = 33 + len(nb); pad = n & 1
    attr = 0x8D55 if isdir else (0x3555 if form2 else 0x0D55)
    # XA field only on streamed files: libcd caches one directory sector, so short records fit more files
    xa = struct.pack('>HHH', 0, 0, attr) + b'XA' + b'\0' * 6 if form2 else b''
    r = bytearray([n + pad + len(xa), 0]) + struct.pack('<I', l) + struct.pack('>I', l) + struct.pack('<I', size) + struct.pack('>I', size)
    r += bytes([97, 1, 1, 0, 0, 0, 0, 2 if isdir else 0, 0, 0]) + struct.pack('<H', 1) + struct.pack('>H', 1) + bytes([len(nb)]) + nb + b'\0' * pad + xa
    return bytes(r)

def parent(d): return d.rsplit('/', 1)[0] if '/' in d else ''

def dirdata(d):
    recs = [rec(b'\0', dl[d], dsize(d), True), rec(b'\1', dl[parent(d)], dsize(parent(d)), True)]
    for name, e in sorted(dirs[d].items()):
        recs.append(rec(name, dl[e['dir']], dsize(e['dir']), True) if 'dir' in e else rec(name, e['lba'], e['size'], False, e.get('form2')))
    buf = bytearray()
    for r in recs:
        if not SPAN and len(buf) % 2048 + len(r) > 2048: buf += b'\0' * (2048 - len(buf) % 2048)
        buf += r
    return bytes(buf) + b'\0' * (dsize(d) - len(buf))

idx = {d: i + 1 for i, d in enumerate(order)}
def pt(be):
    b = bytearray()
    for d in order:
        nm = (d.rsplit('/', 1)[-1] if d else '\0').encode(); par = idx[parent(d)] if d else 1
        b += bytes([len(nm), 0]) + (struct.pack('>IH', dl[d], par) if be else struct.pack('<IH', dl[d], par)) + nm + (b'\0' if len(nm) & 1 else b'')
    return bytes(b)
Lpt, Mpt = pt(False), pt(True)
assert len(Lpt) <= 2048

o = open(out, 'wb'); src = open(sysimg, 'rb'); o.write(src.read(16 * 2352))
pvd = bytearray(2048); pvd[0] = 1; pvd[1:6] = b'CD001'; pvd[6] = 1
pvd[8:40] = b'PLAYSTATION'.ljust(32); pvd[40:72] = b'LE0119'.ljust(32)
pvd[80:88] = struct.pack('<I', total) + struct.pack('>I', total)
for off in (120, 124): pvd[off:off + 4] = struct.pack('<H', 1) + struct.pack('>H', 1)
pvd[128:132] = struct.pack('<H', 2048) + struct.pack('>H', 2048)
pvd[132:140] = struct.pack('<I', len(Lpt)) + struct.pack('>I', len(Lpt))
pvd[140:144] = struct.pack('<I', PT); pvd[148:152] = struct.pack('>I', PT + 2)
pvd[156:190] = rec(b'\0', dl[''], dsize(''), True)[:34]
for off in (190, 318, 446, 574): pvd[off:off + 128] = b' ' * 128
for off in (813, 830, 847, 864): pvd[off:off + 17] = b'0' * 16 + b'\0'
pvd[881] = 1; pvd[1024:1032] = b'CD-XA001'
o.write(form1(16, bytes(pvd), b'\0\0\x09\0'))
t = bytearray(2048); t[0] = 255; t[1:6] = b'CD001'; t[6] = 1; o.write(form1(17, bytes(t), b'\0\0\x89\0'))
for i, blob in enumerate((Lpt, Lpt, Mpt, Mpt)): o.write(form1(18 + i, blob.ljust(2048, b'\0'), b'\0\0\x89\0'))
for d in order:
    dd = dirdata(d); n = len(dd) // 2048
    for k in range(n): o.write(form1(dl[d] + k, dd[k * 2048:(k + 1) * 2048], b'\0\0' + bytes([0x89 if k == n - 1 else 0x08]) + b'\0'))
for d in order:
    for name, e in sorted(dirs[d].items()):
        if 'dir' in e: continue
        if 'raw' in e:
            img, l, c = e['raw']; f = open(img, 'rb'); f.seek(l * 2352)
            for k in range(c):
                s = bytearray(f.read(2352)); s[12:15] = msf(e['lba'] + k); o.write(s)
        else:
            data = e['data']; n = max(1, (len(data) + 2047) // 2048)
            for k in range(n):
                o.write(form1(e['lba'] + k, data[k * 2048:(k + 1) * 2048].ljust(2048, b'\0'), b'\0\0' + bytes([0x89 if k == n - 1 else 0x08]) + b'\0'))
for k in range(150): o.write(form1(total + k, b'\0' * 2048, b'\0\0\x20\0'))
o.close()
open(out[:-4] + '.cue', 'w').write('FILE "%s" BINARY\n  TRACK 01 MODE2/2352\n    INDEX 01 00:00:00\n' % os.path.basename(out))
print('sectors', total, 'dirs', len(order))
