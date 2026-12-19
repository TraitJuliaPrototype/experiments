#!/usr/bin/env python3
"""fc1 (E-608, the cost; as f294 E-605): faults.jl's lists on two builds, compared.

    python3 compare.py <base.tsv> <new.tsv> [<keys-out.tsv>]

Per build: the session's code instances (Julia's owner, valid now), those compiled by facts, those of a method in a fully
typed mode, those whose code starts with fully typed mode's check (a fault), and those with `nodyncall` cleared. Then the
instances both list whose bits differ, each way. With <keys-out.tsv>, the instances whose `nodyncall` the new build sets
where the base clears it are written there, for faults.jl's `verify`.
"""
import sys, gzip
from collections import Counter, defaultdict

def load(p):
    d = defaultdict(list)
    with (gzip.open(p, 'rt') if p.endswith('.gz') else open(p)) as f:
        next(f)
        for l in f:
            k, facts, mode, rt, dyn, check = l.rstrip('\n').split('\t')
            d[(k, facts == 'true')].append((int(mode), rt == 'true', dyn == 'true', check == 'true'))
    return d

def tally(d):
    c = Counter()
    for (k, facts), vs in d.items():
        for mode, rt, dyn, check in vs:
            c['instances'] += 1
            c['by facts'] += facts
            c['in a fully typed mode, by facts'] += (mode != 0 and facts)
            c['checks (a fault)'] += check
            c['nodyncall cleared'] += (not dyn)
            c['nortsite cleared'] += (not rt)
    return c

a, b = load(sys.argv[1]), load(sys.argv[2])
ta, tb = tally(a), tally(b)
print(f"{'':34} {'base':>8} {'new':>8}")
for k in ta.keys() | tb.keys():
    print(f"{k:34} {ta[k]:>8} {tb[k]:>8}")
both = [k for k in a if k in b]
print(f"keys: base {len(a)}, new {len(b)}, both {len(both)}, base only {len(a) - len(both)}, new only {len(b) - len(both)}")
flips = Counter()
gained, lost = [], []
for k in both:
    va, vb = a[k], b[k]
    if len(va) != 1 or len(vb) != 1:
        flips['several code instances'] += 1
        if any(not v[2] for v in va) and all(v[2] for v in vb):
            gained.append(k)
        continue
    (ma, ra, da, ca), (mb, rb, db, cb) = va[0], vb[0]
    if ra != rb: flips['nortsite differs'] += 1
    if da and not db: flips['nodyncall cleared by the new build only'] += 1; lost.append(k)
    if db and not da: flips['nodyncall set by the new build only'] += 1; gained.append(k)
    if ca and not cb: flips['a check the new build drops'] += 1
    if cb and not ca: flips['a check the new build adds'] += 1
for k, v in sorted(flips.items()):
    print(f"{k:42} {v}")
for k in sorted(lost):
    print("  cleared by the new build only:", k[0], "facts" if k[1] else "plain")
print("set by the new build only (each verified by faults.jl verify):")
for k in sorted(gained):
    print(f"  {'facts' if k[1] else 'plain'}  {k[0][:220]}")
if len(sys.argv) > 3:
    with open(sys.argv[3], 'w') as f:
        for k in gained:
            f.write(f"{k[0]}\t{'true' if k[1] else 'false'}\n")
