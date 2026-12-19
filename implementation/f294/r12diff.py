#!/usr/bin/env python3
"""open issue 294 (f294), E-604: reader 12's lines (the walk against the record's query) of two shadow runs, line by line,
each that one run has more of:  python3 r12diff.py <base logs, comma-separated> <new logs, comma-separated>."""
import sys, collections
def load(files):
    out = collections.Counter()
    for f in files:
        for line in open(f, encoding='utf-8', errors='replace'):
            p = line.rstrip('\n').split('\t')
            if p[0] == 'reader12':
                out[tuple(p[1:])] += 1
    return out
a = load(sys.argv[1].split(',')); b = load(sys.argv[2].split(','))
for k in sorted(set(a) | set(b)):
    if a[k] != b[k]:
        print(('base ' if a[k] > b[k] else 'new  '), a[k], b[k], ' | '.join(x[:150] for x in k))
