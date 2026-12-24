#!/usr/bin/env python3
"medians.py <log of first.sh>...: per program and way, the first check's median and range, the base and the stage"
import sys, statistics as st
for f in sys.argv[1:]:
    d = {}
    for l in open(f):
        x = l.rstrip("\n").split("\t")
        if len(x) >= 9 and x[1] == "STREAMS": d.setdefault((x[2], x[3]), {}).setdefault(x[0], []).append((float(x[6]), x[8], x[4]))
    print(f)
    for k, v in d.items():
        if len(v) < 2: continue
        b, s = (st.median(t for t, _, _ in v[a]) for a in ("base", "stage"))
        r = {a: f"{min(t for t,_,_ in v[a]):.2f}-{max(t for t,_,_ in v[a]):.2f}, {v[a][0][1]} codes, {v[a][0][2]}" for a in v}
        print(f"  {k[0]:7} {k[1]:7} base {b:.2f} s ({r['base']})  stage {s:.2f} s ({r['stage']})  {100*(s/b-1):+.1f} %  n={len(v['base'])}")
