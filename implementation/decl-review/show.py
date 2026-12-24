# show.py <file> [regex] [statuses]: judge.py's judgement of each case, on both arms, with what was said
import sys, re
def rows(f):
    out = {}
    for l in open(f):
        x = l.rstrip('\n').split('\t')
        if len(x) < 8: continue
        n, want, order, loads, _, now, u, run = x[:8]; build = x[8] if len(x) > 8 else ''
        ref = re.findall(r'(?:^| ## )(\w+) REFUSED', loads) + (['U'] if 'U REFUSED' in u else [])
        fine = run.startswith('returns') and build.startswith('BUILD builds')
        s = ('LOST' if ref else 'ok' if fine else 'RAISES') if want == 'ok' else ('runs' if fine else 'HOLE') if not ref else 'BLAMED U' if ref == ['U'] else 'ref ' + ref[0]
        out[n, order] = (want, s, loads, now, u, run, build)
    return out
f = sys.argv[1]; a = rows('logs/%s-new.tsv' % f); b = rows('logs/%s-base.tsv' % f)
rx = sys.argv[2] if len(sys.argv) > 2 else '.'; v = len(sys.argv) > 3
for k in a:
    if not re.search(rx, k[0]): continue
    x, y = a[k], b.get(k, ('', '-') + ('',) * 5)
    print('%-20s %-4s %-4s new %-9s base %-9s run %s %s' % (k[0], k[1], x[0], x[1], y[1], x[5][:70], x[6][:60]))
    if v:
        print('   L:', x[2][:900]); print('   now:', x[3][:300]); print('   U:', x[4][:400])
        if sys.argv[3] == 'b': print('   BASE L:', y[2][:500], '|', y[4][:200], '|', y[5][:100])
