#!/usr/bin/env python3
# trace.py <session.trace> <session-trace.tsv>: what was compiled for each input, in order (--trace-compile-timing)
import sys, re
lines = [l.rstrip("\n") for l in open(sys.argv[1], errors="replace") if "precompile(" in l]
k = 0
for row in open(sys.argv[2]).read().splitlines()[1:]:
    name, secs, n, st = row.split("\t"); n = int(n); part = lines[k:k + n]; k += n
    ms = [float(m.group(1)) for l in part for m in [re.match(r"#=\s*([\d.]+) ms", l)] if m]
    print(f"== {name}\t{secs} s\t{n} instances\t{sum(ms):.0f} ms")
    if len(sys.argv) > 3 and any(name.startswith(p) for p in sys.argv[3:]):
        for l in part: print("   " + re.sub(r"\) (#=.*=#)?$", ")", l)[:260])
