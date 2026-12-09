#!/usr/bin/env python3
"""X-7's ranking: the rows of x7.jl's TSVs, per function of Base: the programs and signatures that reach a site there,
the refused calls and the "no method" statements, ranked by sources reached, then sites.
    x7rank.py logs/x7-<tag>-*.tsv"""
import sys, collections, os
by = collections.defaultdict(lambda: {"src": set(), "refused": 0, "nomethod": 0, "lines": collections.Counter()})
srcs = set()
for f in sys.argv[1:]:
    lab = os.path.basename(f)[3:-4]
    for i, line in enumerate(open(f)):
        if i == 0: continue
        src, kind, fn, file, ln, call = line.rstrip("\n").split("\t", 5)
        s = lab if "standins" not in lab else "standins: " + src
        srcs.add(s)
        d = by[fn]; d["src"].add(s); d[kind] += 1
        d["lines"][f"{os.path.basename(file)}:{ln} {call[:90]}"] += 1
print(f"X-7: {len(by)} functions of Base hold a site; sources with a site in Base: {len(srcs)}")
print(f"{'function of Base':45} {'sources':>7} {'refused':>8} {'no method':>10}")
rank = sorted(by.items(), key=lambda kv: (-len(kv[1]['src']), -(kv[1]['refused'] + kv[1]['nomethod']), kv[0]))
for fn, d in rank:
    print(f"{fn[:45]:45} {len(d['src']):7} {d['refused']:8} {d['nomethod']:10}")
print()
for fn, d in rank[:25]:
    print(f"== {fn}: {', '.join(sorted(d['src']))[:300]}")
    for l, n in d["lines"].most_common(4):
        print(f"   {n:3} {l}")
