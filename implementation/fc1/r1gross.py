#!/usr/bin/env python3
"""f294 after its review: reader 1's lines (the code's bits against the rows) of the base and a run, over every log of
the comparison set, gross and net by direction: in I1's direction (a bit cleared that no row explains) and the other
(a row that says a call is left to dispatch where the bit is set). Stand-ins are numbered by the order of a check
(`Opaque{100027}`), so their numbers are masked before lines are compared.
    python3 r1gross.py <label> [-v]     (in logs/; the base is b0, gb0)"""
import collections, re, sys
lab = sys.argv[1]; verbose = '-v' in sys.argv
mask = lambda s: re.sub(r'Opaque(_\d+|\{\d+\}|\d+)', 'Opaque#', s)
def load(files):
    d = collections.Counter(); cls = {}
    for f in files:
        for l in open(f, errors='replace'):
            if not l.startswith('reader1\t'): continue
            p = l.rstrip('\n').split('\t')
            k = (p[1], mask(p[3]), p[5].strip(), p[7].strip(), p[9].strip(), p[11].strip())
            d[k] += 1; cls[k] = p[2]
    return d, cls
def direction(k):
    if (k[3] == 'false' and k[5] != 'true') or (k[2] == 'false' and k[4] != 'true'): return 'I1'
    return 'other'
cases = ('cprows', 'session', 'rows', 'tablecore', 'odecore')
a, ca = load([f'shadow-{c}-b0.log' for c in cases] + ['shadow-gb0.log'])
b, cb = load([f'shadow-{c}-{lab}.log' for c in cases] + [f'shadow-g{lab}.log'])
tot = collections.Counter(); new = collections.Counter(); gone = collections.Counter()
for k in set(a) | set(b):
    d = direction(k)
    tot[('base', d)] += a[k]; tot[(lab, d)] += b[k]
    if b[k] > a[k]: new[d] += b[k] - a[k]
    if a[k] > b[k]: gone[d] += a[k] - b[k]
for d in ('I1', 'other'):
    print(f"{d:6} base {tot[('base', d)]}, {lab} {tot[(lab, d)]}: new {new[d]}, gone {gone[d]}")
if verbose:
    for k in sorted(set(a) | set(b), key=lambda k: (direction(k), k[1])):
        if a[k] != b[k]:
            print(f"  {direction(k):5} {'+' if b[k] > a[k] else '-'}{abs(b[k] - a[k])} {k[0]:8} {(cb.get(k) or ca.get(k)):20} {k[1][:120]}")
