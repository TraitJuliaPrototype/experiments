# the entries whose verdict differs between two logs of path.sh, and what is still said of the names given.   entries.py <before.log> <after.log> [name…]
import sys, collections
def rd(p):
    d = collections.defaultdict(list); f = collections.defaultdict(list); cur = None
    for l in open(p):
        c = l.rstrip('\n').split('\t')
        if c[0] == 'V': cur = (c[1], c[4], c[5][:80]); d[c[1], c[4]].append(c[3])
        elif c[0] == 'F': f[cur].append(' '.join((c[1], c[2], c[3][:260])))
    return d, f
(a, fa), (b, fb) = rd(sys.argv[1]), rd(sys.argv[2]); n = lambda x: sum(v == 'pass' for v in x); up = down = 0
for k in sorted(set(a) | set(b)):
    x, y = n(a[k]), n(b[k])
    if x != y: print(k[0], k[1], f'pass {x} of {len(a[k])} -> {y} of {len(b[k])}'); up += max(y - x, 0); down += max(x - y, 0)
print('entries that pass now:', up, 'that no longer pass:', down)
for k in fb:
    if k[1] in sys.argv[3:]: print('--', *k); [print('    ', x) for x in dict.fromkeys(fb[k])]
