"""Code coverage from MAME debugger traces (`trace file,cpu,noloop`).

  python tools/tracecov.py add cov.txt trace.log [...]     fold trace(s) into cov.txt (one hex address per line), then
                                                         delete the traces (they run to gigabytes)
  python tools/tracecov.py gaps cov.txt start end [min]    uncovered stretches of at least min bytes (default 16) between
                                                         covered addresses, inside start..end
"""
import os, re, sys

LINE = re.compile(rb"^([0-9A-F]{4,8}): ")


def load(p):
    return {int(l, 16) for l in open(p)} if os.path.exists(p) else set()


def add(cov, traces):
    seen = load(cov)
    for t in traces:
        with open(t, "rb") as f:
            for l in f:
                m = LINE.match(l)
                if m: seen.add(int(m.group(1), 16))
    open(cov, "w").write("".join(f"{a:06x}\n" for a in sorted(seen)))
    for t in traces: os.remove(t)
    return len(seen)


def gaps(seen, start, end, mn=16):
    a = sorted(x for x in seen if start <= x < end)
    return [(x, y) for x, y in zip(a, a[1:]) if y - x >= mn]


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "add":
        print(add(sys.argv[2], sys.argv[3:]), "addresses")
    elif cmd == "gaps":
        mn = int(sys.argv[5], 0) if len(sys.argv) > 5 else 16
        for x, y in gaps(load(sys.argv[2]), int(sys.argv[3], 16), int(sys.argv[4], 16), mn): print(f"{x:06X} .. {y:06X}  ({y - x})")
    else:
        assert gaps({0, 2, 40, 42}, 0, 100) == [(2, 40)]; assert LINE.match(b"000224: bne $22c").group(1) == b"000224"; print("ok")
