# cmp.py <file> [regex]: a twins file's judgement on both arms, where it is not ok on the new one or differs
import sys, re
def rows(f): return {x[0]: x for x in (l.rstrip('\n').split('\t') for l in open(f)) if len(x) >= 7}
a, b = (rows('logs/%s-%s.tsv' % (sys.argv[1], k)) for k in ('new', 'base')); rx = sys.argv[2] if len(sys.argv) > 2 else '.'
for n, x in a.items():
    y = b.get(n, ['', '', '', '-', '', '', ''])
    if (x[3] != 'ok' or y[3] != 'ok' or rx != '.') and re.search(rx, n): print('%-24s new %-16s base %-16s %s | %s' % (n, x[3], y[3], re.sub(r'\s*g: ', ' ', x[5])[:int(sys.argv[3]) if len(sys.argv) > 3 else 170], x[6][:int(sys.argv[3]) if len(sys.argv) > 3 else 200]))
