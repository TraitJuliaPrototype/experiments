#!/usr/bin/env python3
# w316-review (E-681, E-682): compare two dumps of prog/cidump.jl or prog/appdump.jl, instance by instance.
#     python3 cidiff.py logs/cidump-next.txt.gz logs/cidump-w316.txt.gz [logs/cidump-vanilla.txt.gz]
# Prints the instances in each, the specializations only in one, and for those in both the counts whose result type,
# exception type, effects or inferred size differ (each difference of the first three listed); with a third dump, each
# of those differences' value there.
import gzip, collections, sys
def load(p):
    d = collections.defaultdict(list)
    for l in gzip.open(p, 'rt'):
        f = l.rstrip('\n').split('\t'); d[f[0]].append(tuple(f[1:]))
    return d
a, b = load(sys.argv[1]), load(sys.argv[2]); c = load(sys.argv[3]) if len(sys.argv) > 3 else None
both = [k for k in a if k in b]
print('instances', sum(map(len, a.values())), sum(map(len, b.values())), '; shared specializations', len(both),
      '; only in the first', sum(1 for k in a if k not in b), '; only in the second', sum(1 for k in b if k not in a))
print('inferred bytes only in the first', sum(int(x[3]) for k in a if k not in b for x in a[k] if int(x[3]) > 0),
      '; only in the second', sum(int(x[3]) for k in b if k not in a for x in b[k] if int(x[3]) > 0))
cnt = collections.Counter(); sizes = []
for k in both:
    if len(a[k]) != len(b[k]): cnt['count'] += 1; continue
    for x, y in zip(sorted(a[k]), sorted(b[k])):
        for i, nm in enumerate(['rt', 'exct', 'effects', 'size']):
            if x[i] != y[i]:
                cnt[nm] += 1
                if nm == 'size': sizes.append(int(y[3]) - int(x[3]))
                else: print(' ', nm, '|', k[:140], '|', x[i], '->', y[i], '| third:', (c[k][0][i] if c is not None and k in c else '-'))
print('differ:', dict(cnt), '; inferred size: smaller', sum(1 for s in sizes if s < 0), 'larger', sum(1 for s in sizes if s > 0), 'sum', sum(sizes))
