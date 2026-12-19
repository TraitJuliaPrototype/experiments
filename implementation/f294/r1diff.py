#!/usr/bin/env python3
"""open issue 294 (f294), E-604: reader 1's lines (the code's bits against the rows) of two shadow runs, by (mode, instance, the
bits, the record's answers), each that one run has more of.  Run in logs/: python3 ../r1diff.py <case>... (shadow-<case>-b0.log
against shadow-<case>-f1.log)."""
import sys, collections
def load(p):
    d = collections.Counter(); full = {}
    for l in open(p):
        if not l.startswith('reader1\t'): continue
        f = l.rstrip('\n').split('\t')
        key = (f[1], f[3], f[5], f[7], f[9], f[11])   # mode, instance, code nortsite, code nodyncall, record site, record dyn
        d[key] += 1; full[key] = (f[2], f[-1][:300])
    return d, full
for c in sys.argv[1:]:
    a, fa = load(f'shadow-{c}-b0.log'); b, fb = load(f'shadow-{c}-f1.log')
    print('==', c, 'base', sum(a.values()), 'new', sum(b.values()))
    for k in sorted(set(a) | set(b)):
        if a[k] != b[k]:
            print(' base' if a[k] > b[k] else ' new ', a[k], b[k], '| mode', k[0], '| code rt', k[2].strip(), 'dyn', k[3].strip(), '| record site', k[4].strip(), 'dyn', k[5].strip(), '|', k[1][:150], '|', (fa.get(k) or fb.get(k))[0])
