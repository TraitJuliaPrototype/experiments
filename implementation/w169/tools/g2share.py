#!/usr/bin/env python3
"""E-554: what a session compiles, by W-120's class and by the G2 bit (census column 9): the part a store keyed by
content could hold is the deep class (facts §2.2, §12).    g2share.py <census file>"""
import sys; sys.dont_write_bytecode = True
import importlib.util, os, re
from collections import defaultdict
here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("ct", os.path.join(here, "..", "..", "w120", "classify_trace.py"))
ct = importlib.util.module_from_spec(spec); spec.loader.exec_module(ct)
src = open(os.path.join(here, "top.py")).read()
HARNESS = re.compile(eval(re.search(r'HARNESS = re\.compile\((r".*")\)', src).group(1)))
tot = defaultdict(lambda: [0, 0.0])
for l in open(sys.argv[1]):
    f = l.rstrip("\n").split("\t")
    if len(f) < 9 or f[0] != "CI" or HARNESS.search(f[7]): continue
    tot[(ct.classify(f[7], f[4] == "again"), f[8])][0] += 1
    tot[(ct.classify(f[7], f[4] == "again"), f[8])][1] += float(f[1]) + float(f[2])
print("| class | deep G2: instances, ms | not: instances, ms |\n|---|---|---|")
for c in sorted({k[0] for k in tot}):
    a = tot.get((c, "g2"), [0, 0]); b = tot.get((c, "nog2"), [0, 0])
    print(f"| {c} | {a[0]}, {a[1]:.0f} | {b[0]}, {b[1]:.0f} |")
g = sum(v[1] for k, v in tot.items() if k[1] == "g2"); n = sum(v[1] for k, v in tot.items() if k[1] == "nog2")
print(f"| all | {sum(v[0] for k, v in tot.items() if k[1] == 'g2')}, {g:.0f} | {sum(v[0] for k, v in tot.items() if k[1] == 'nog2')}, {n:.0f} |")
