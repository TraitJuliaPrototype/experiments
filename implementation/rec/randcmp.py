# randcmp.py : rand.sh's outputs in the current directory. Per arm: programs finished, instances, those whose type depends on the order of inference, wrong and stale values. Then pairs
# of arms over the programs both finished: the type each function gets when it is asked first (rand.jl's lines `A seed key type`).
import glob, re
from collections import defaultdict
A, S = defaultdict(dict), defaultdict(dict)
for a in ('base.mixed', 'stage.mixed', 'base.twin', 'stage.twin', 'vanilla.twin'):
    for f in glob.glob(a + '-*'):
        cur, seed = {}, None
        for l in open(f, errors='replace'):
            if l.startswith('A '):
                p = l.rstrip('\n').split(' ', 2); m = re.match(r'(\(.*?, ".*?", (?:true|false)\)) (.*)', p[2]); seed = int(p[1]); cur[m.group(1)] = m.group(2)
            elif l.startswith('STAT '):
                if seed is not None: A[a][seed] = cur; S[a][seed] = dict(x.split('=') for x in l.split()[1:])
                cur, seed = {}, None
for a in S:
    t = defaultdict(int)
    for d in S[a].values():
        for k, v in d.items(): t[k] += int(v)
    print(a, 'programs', len(S[a]), {k: t[k] for k in ('instances', 'orderdep', 'orderprog', 'values', 'wrongvalue', 'stale', 'liveondead', 'error')})
for x, y in (('base.twin', 'stage.twin'), ('stage.twin', 'vanilla.twin'), ('base.twin', 'vanilla.twin'), ('base.mixed', 'stage.mixed')):
    c = sorted(set(A[x]) & set(A[y])); n = d = 0; od = [0, 0]; ex = []
    for s in c:
        for k in A[x][s].keys() & A[y][s].keys():
            n += 1
            if A[x][s][k] != A[y][s][k]: d += 1; ex.append((s, k, A[x][s][k], A[y][s][k]))
        od[0] += int(S[x][s].get('orderdep', 0)); od[1] += int(S[y][s].get('orderdep', 0))
    print(x, 'against', y, 'over', len(c), 'programs:', n, 'types,', d, 'differ; by order', od[0], 'and', od[1])
    for e in ex[:4]: print('   ', *e)
    if x == 'base.mixed':
        with open('differ.tsv', 'w') as o:
            for e in ex: print(e[0], *e[1:], sep='\t', file=o)      # (randkind.jl says which are narrower and which wider)
