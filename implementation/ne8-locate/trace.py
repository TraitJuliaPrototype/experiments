#!/usr/bin/env python3
"""The methods Julia compiled during a check (--trace-compile's lines), summed by the function: python3 trace.py <file> [n]"""
import re, sys, collections
c = collections.Counter(); k = collections.Counter(); ex = {}
for l in open(sys.argv[1]):
    m = re.match(r"\s*#=\s*([0-9.]+) ms.*?=# precompile\(Tuple\{(.*)\}\)", l)
    if not m: continue
    s = m[2]; d = 0; f = s
    for i, ch in enumerate(s):
        d += ch in "{(["; d -= ch in "})]"
        if ch == "," and d == 0: f = s[:i]; break
    c[f] += float(m[1]); k[f] += 1
    if f not in ex or float(m[1]) > ex[f][0]: ex[f] = (float(m[1]), s)
print(f"{sys.argv[1].split('/')[-1]}: {sum(k.values())} methods, {sum(c.values()):.0f} ms")
for f, v in c.most_common(int(sys.argv[2]) if len(sys.argv) > 2 else 22): print(f"{v:8.1f} ms {k[f]:4d}  {f[:70]}   e.g. {ex[f][0]} ms {ex[f][1][:170]}")
