#!/usr/bin/env python3
"""W-195b: a run's verdicts and failing items against the stage W-195a's full2-next run.
    python3 -I compare.py <new run dir> <old run dir>"""
import sys, os, re, collections
new, old = sys.argv[1:3]
rd = lambda d, o, e: [l.rstrip('\n') for l in open(os.path.join(d, o + e), errors='replace')] if os.path.exists(os.path.join(d, o + e)) else None
def norm(l):   # times and counts that vary from run to run
    return re.sub(r'\s+\d+$', '', re.sub(r'\(\d+ s\)', '', l))
for o in ['corpus', 'gates', 'lib', 'suites', 'mbuilds', 'base', 'scan', 'record', 'sagc']:
    a, b = rd(new, o, '.fails'), rd(old, o, '.fails')
    if b is None:
        print('%-8s new only: %d failing items' % (o, len(a or []))); continue
    ca, cb = collections.Counter(map(norm, a)), collections.Counter(map(norm, b))
    print('%-8s new %d items, old %d; only in new: %d, only in old: %d' % (o, len(a), len(b), sum((ca - cb).values()), sum((cb - ca).values())))
    for l in list((ca - cb))[:8]: print('    new only:', l[:300])
    for l in list((cb - ca))[:8]: print('    old only:', l[:300])
