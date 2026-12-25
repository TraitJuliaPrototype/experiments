# arms.py <arm> <arm> <file…>: the cases whose judgement differs between two arms
import re, sys
def rows(f):
    out = {}
    for l in open(f):
        x = l.rstrip('\n').split('\t')
        if len(x) < 8: continue
        n, want, order, loads, _, now, u, run = x[:8]; build = x[8] if len(x) > 8 else ''
        ref = re.findall(r'(?:^| ## )(\w+) REFUSED', loads) + (['U'] if 'U REFUSED' in u else [])
        fine = run.startswith('returns') and build.startswith('BUILD builds')
        out[n, order] = ('LOST' if ref else 'ok' if fine else 'RAISES') if want == 'ok' else ('runs' if fine else 'HOLE') if not ref else 'BLAMED U' if ref == ['U'] else 'ref ' + ref[0]
    return out
for f in sys.argv[3:]:
    a, b = (rows('logs/%s-%s.tsv' % (f, k)) for k in sys.argv[1:3])
    for k in a:
        if a[k] != b.get(k): print('%-12s %-22s %-4s %s -> %s' % (f, *k, a[k], b.get(k)))
