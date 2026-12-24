# plaincmp.py <dump a> <dump b> : ord-review's dump.jl rows as sets: a signature and policy with the same number of rows in both is compared as a multiset (two methods, or two
# binding partitions, can share a signature), so no difference comes from the order of a table. Signatures of the compiler's own functions are counted apart.
import sys
from collections import defaultdict, Counter
def rd(p):
    d = defaultdict(list)
    for l in open(p, errors='replace'):
        f = l.rstrip('\n').split('\t'); d[(f[0], f[1])].append(tuple(f[2:]))
    return d
a, b = rd(sys.argv[1]), rd(sys.argv[2]); C = Counter(); show = []
for k in a.keys() | b.keys():
    pol, own = k[1], 'compiler' if k[0].startswith(('Compiler ', 'Base.Compiler ')) or 'Compiler.' in k[0] else 'other'
    if k not in a or k not in b: C[(pol, own, 'only ' + ('stage' if k not in a else 'base'))] += 1; continue
    x, y = sorted(a[k]), sorted(b[k])
    if len(x) != len(y): C[(pol, own, 'other number of rows')] += 1; continue
    C[(pol, own, 'compared')] += 1
    if [r[0] for r in x] != [r[0] for r in y]: C[(pol, own, 'TYPE differs')] += 1; show.append(('TYPE', k, x, y))
    elif x != y: C[(pol, own, 'bits differ')] += 1; show.append(('bits', k, x, y))
for k in sorted(C): print('  ', *k, C[k])
for s in sorted(show, key=str): print('  ', s[0], s[1][1], s[1][0][:230], s[2], '->', s[3])
