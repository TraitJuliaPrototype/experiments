#!/usr/bin/env python3
"""W-191: a trimmed build's errors grouped by the innermost frame in the packages' or the program's code
(CSV, DataFrames, Tables, TraitWorld, Main), with the error's first line.
usage: bysite.py <build.log> [n]"""
import re, sys, collections
txt = open(sys.argv[1], errors='replace').read()
n = int(sys.argv[2]) if len(sys.argv) > 2 else 60
blocks = re.split(r'\n(?=(?:Error|Warning) #\d+:)', txt)
c = collections.Counter(); ex = {}
for b in blocks:
    m = re.match(r'(Error) #\d+: (.*)', b)
    if not m: continue
    msg = re.sub(r'\s+', ' ', m.group(2))[:110]
    locs = re.findall(r'^\s*\[\d+\] (.*)\n\s*@ (\S+) (\S+)', b, re.M)
    pk = [(fn, mod, loc) for fn, mod, loc in locs if mod.split('.')[0] in ('CSV', 'DataFrames', 'Tables', 'Main', 'TraitWorld', 'PooledArrays')]
    key = (pk[0][1] + ' ' + pk[0][2].split('/')[-1] + ' ' + pk[0][0][:60]) if pk else '(none) ' + (locs[0][2].split('/')[-1] if locs else '')
    c[key] += 1; ex.setdefault(key, msg)
for k, v in c.most_common(n):
    print(f"{v:4d}  {k}\n        {ex[k]}")
