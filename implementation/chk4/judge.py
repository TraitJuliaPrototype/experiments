# chk4: what each line of load.jl's says of the check.   judge.py [-v] <log…>
# HOLE: every module passes, U too, and the call raises or does not build. BLAMED U: W, L, X pass and only U is refused. LOST: a right case where a module is refused.
# DIFFER: the orders of a case give different answers.
import sys, re, collections
v = '-v' in sys.argv
for f in [a for a in sys.argv[1:] if a != '-v']:
    k = collections.Counter(); names = collections.defaultdict(list); by = collections.defaultdict(set)
    def note(s, n): k[s] += 1; names[s].append(n)
    for l in open(f):
        x = l.rstrip('\n').split('\t')
        if l.rstrip().endswith(' LOST'): note('NO ANSWER', l.strip()[:80]); continue
        if len(x) < 8: continue
        n, want, order, loads, _, now, u, run = x[:8]; build = x[8] if len(x) > 8 else ''
        ref = re.findall(r'(?:^| ## )(\w+) REFUSED', loads) + (['U'] if 'U REFUSED' in u else [])
        fine = run.startswith('returns') and build.startswith('BUILD builds')
        if want == 'ok': s = 'LOST' if ref else 'ok' if fine else 'RAISES'
        elif not ref: s = 'runs' if fine else 'HOLE'
        elif ref == ['U']: s = 'BLAMED U'
        else: s = 'refused ' + ref[0]
        note(s, n + ' [' + order + ']'); by[n].add(s)
    d = [n for n, s in by.items() if len(s) > 1]
    print(f.split('/')[-1] + ':', ', '.join('%s %d' % (a, k[a]) for a in sorted(k)) + '; DIFFER by order', len(d))
    if v:
        for a in sorted(names):
            if a not in ('ok', 'refused L'): print('   ', a + ':', '; '.join(names[a]))
        print('    DIFFER:', '; '.join('%s (%s)' % (n, ' | '.join(sorted(by[n]))) for n in d))
