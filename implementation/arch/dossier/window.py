#!/usr/bin/env python3
# window.py <steps.tsv> <step>: the samples of `perf script` (stdin) that lie in one step
import sys, re
r = next(l.split("\t") for l in open(sys.argv[1]).read().splitlines() if l.startswith(sys.argv[2])); a = float(r[4]); b = a + float(r[1])
keep = False; new = True
for l in sys.stdin:
    if new:
        m = re.search(r"\s(\d+\.\d+):", l); keep = bool(m) and a <= float(m[1]) <= b
    new = not l.strip()
    if keep: sys.stdout.write(l)
