# count.py <dir of count.sh> [<seed> <n>]: what each rule makes of the methods. A method is one written definition (its forms with default arguments and keywords count once).
# With a seed: n programs with no number bound that need one type, drawn at random.
import sys, glob, collections, random, re
D = sys.argv[1]; RULES = ['Ci', 'S', 'S*', 'O', 'O*', 'C']; V = {}; F = collections.defaultdict(list); K = {}
for f in sorted(glob.glob(D + '/*.tsv')):
    for l in open(f, errors='replace'):
        p = l.rstrip('\n').split('\t')
        if p[0] == 'K': K[p[1]] = p[2:]
        if p[0] == 'F' and p[3] != '_equation_value': F[tuple(p[1:4])].append(p[4:])
        if p[0] != 'V' or p[3] == '_equation_value': continue        # (made by `@implement … where`, not written)
        V.setdefault(tuple(p[1:4]), []).append(dict(where=p[4], var=p[5], ub=p[6], sb=p[7], num=p[8], **dict(zip(RULES, p[9:15]))))
PORT = ['TableCore', 'CSVCore', 'PlotCore', 'Backend', 'TraitArrayTools', 'ODECore']; COMP = ['Uncertain', 'RingBuffers', 'SortedMaps', 'Numerics', 'TextTables', 'Lab']
closed = lambda k, r: any(v[r] != 'open' for v in V[k])
asks = lambda k, r: any(v[r] == 'need' for v in V[k])
right = lambda k: not closed(k, 'Ci')
def row(name, ks):
    n = len(ks); w = sum(right(k) for k in ks)
    shut = lambda r: sum(1 for k in ks if right(k) and closed(k, r)); ask = lambda r: sum(1 for k in ks if asks(k, r))
    print(f"| {name} | {n} | {w} | {n - w} | " + ' | '.join(f'{ask(r)} | {shut(r)}' for r in ('S', 'S*', 'O', 'O*')) + f" | {shut('C')} |")
print('| Where | Methods asked | right at a union | need one type | S: annotations | S: right ones closed | S*: annotations | closed | O: annotations | closed | O*: annotations | closed | C\': right ones closed (each a word to open) |\n' + '|---' * 13 + '|')
mods = [k for k in V if k[0] in PORT + COMP]
for m in PORT + COMP: row(m, [k for k in mods if k[0] == m])
row('**twelve modules**', mods); row('- exported', [k for k in mods if any(v['where'] == 'exported' for v in V[k])])
row('- without Uncertain and Numerics', [k for k in mods if k[0] not in ('Uncertain', 'Numerics')])
row('programs, any T (547)', [k for k in V if k[0].startswith('any')]); row('programs, T <: Shape (321)', [k for k in V if k[0].startswith('Shape')])
for r in ('S', 'S*', 'O', 'O*'):
    print(f'\n{r}: the methods of the twelve modules whose author has to annotate, by the bound of the variable')
    c = collections.defaultdict(list)
    for k in mods:
        for v in V[k]:
            if v[r] == 'need': c[v['ub'] + (f" (its struct: {v['sb']})" if v['sb'] else '')].append(k)
    for b, ks in sorted(c.items(), key=lambda x: -len(x[1])): print(f'- {b}: {len(set(ks))}: ' + ', '.join(f'{k[0]} `{k[2]}` {k[1]}' for k in sorted(set(ks))[:20]))
for r in ('S', 'S*', 'O', 'O*'):
    print(f'\n{r}: the methods of the twelve modules that are right at a union and closed by the bound')
    c = collections.defaultdict(set)
    for k in mods:
        if right(k):
            for v in V[k]:
                if v[r] != 'open': c[v['ub'] + (f" (its struct: {v['sb']})" if v['sb'] else '')].add(k)
    for b, ks in sorted(c.items(), key=lambda x: -len(x[1])): print(f'- {b}: {len(ks)}: ' + ', '.join(f'{k[0]} `{k[2]}`' for k in sorted(ks)[:12]) + (' …' if len(ks) > 12 else ''))
if len(sys.argv) > 2:
    other = [k for k in V if re.match(r'(any|Shape)\d', k[0]) and all(v['num'] == 'other' for v in V[k])]
    print(f"\nPrograms with no number bound: {len(other)} methods; {sum(not right(k) for k in other)} need one type; of these {sum(not right(k) and not asks(k, 'S') for k in other)} are closed by `Comparable` with no message (S, O), and the author of {sum(asks(k, 'S') for k in other)} is refused.")
    a0 = [k for k in other if k[0].startswith('any')]; print(f"At any T alone: {len(a0)}, {sum(not right(k) for k in a0)} need one type, {sum(asks(k, 'S') for k in a0)} refused.")
    pop = sorted(k for k in other if asks(k, 'S')); short = lambda s: re.sub(r'TraitWorld\.(StandIns\.)?|_under_\w+|Main\.', '', s)
    drawn = set(random.Random(int(sys.argv[2])).sample(pop, int(sys.argv[3])))
    print(f'The refused ones; * {len(drawn)} drawn with seed {sys.argv[2]}:')
    for k in sorted(pop, key=lambda k: k not in drawn):
        print(f"\n{'*' if k in drawn else ' '} {k[0]}  " + F[k][0][2])
        for f in F[k][:2]: print('     ', f[0], ':', short(f[1])[:330])
