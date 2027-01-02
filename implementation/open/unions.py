# unions.py <dir of unions.sh> [<seed> <n>]: the counts of unions.jl. A method is one written definition: its forms with default arguments and keywords count once.
# With a seed: n methods of the twelve modules that need one type, drawn at random, for the judgement by hand.
import sys, re, glob, collections, random
D = sys.argv[1]; M = {}; F = collections.defaultdict(list); N = collections.defaultdict(list); R = {}; X = 0
for f in sorted(glob.glob(D + '/*.tsv')):
    for l in open(f, errors='replace'):
        p = l.rstrip('\n').split('\t'); k = tuple(p[1:4])
        if p[0] == 'X': X += 1
        elif len(p) < 5 or p[3] == '_equation_value': continue        # (made by `@implement … where`, not written)
        elif p[0] == 'M' and len(p) >= 9: M.setdefault(k, []).append(dict(where=p[4], names=p[5], vars=p[6], open=p[7], state=p[8]))
        elif p[0] == 'F' and len(p) >= 9: F[k].append(p[4:])
        elif p[0] == 'N': N[k].append(p[4:])
        elif p[0] == 'R': R[k] = p[5]
short = lambda s: re.sub(r'TraitWorld\.(StandIns\.)?', '', s)
S = r'Opaque[_{]\d+[}\w]*'; UNION = r'Union\{' + S + ', ' + S + r'\}'
CLASSES = ['an operation of the bound takes two values of one type', 'the type `T` itself is asked', 'a method or constructor with one variable is given two values',
           'a container made from one value, where one of `T` is wanted', 'calls a method that needs one type', 'nothing is stated at a union', 'not read by the check']
def decisive(f):
    kind, msg = f[1], short(f[3])
    t = re.sub(r'.*?(?:no method[^:]*: |call\'s type, )', '', msg, count=1)
    if kind == 'notyet' or kind == 'builtin' or kind == 'dispatch': return 6
    if re.match(r"Tuple\{typeof\(convert\), Type\{" + UNION + r"\}, ", t): return 1
    if re.match(r"Tuple\{typeof\(convert\), ", t): return 3
    if kind == 'undeclared' and re.match(r'nothing states what `\W+\(.*' + S + '.*, .*' + S, msg): return 0
    if kind in ('undeclared', 'given', 'branch'): return 5
    if re.search(r'under the bound', msg): return 2
    if re.match(r"Tuple\{typeof\([^)]*\), (.*, )?Type\{" + UNION, t) or re.match(r"Tuple\{Type\{" + UNION, t): return 1
    return 0
def group(k):
    ms = M[k]; states = [m['state'] for m in ms]
    s = 'one' if 'one' in states else 'takes' if 'takes' in states else states[0] if 'refused' not in states else 'refused'
    if s != 'one': return s, None, None
    own = sorted((decisive(f), i) for i, f in enumerate(F[k]) if f[0] == 'own' and decisive(f) < 5)
    if own: c, i = own[0]; f = F[k][i]; return s, c, f'{f[2]}  {f[4]}'
    if N[k] or any(f[0] == 'in' and decisive(f) < 5 for f in F[k]):
        n = N[k][0] if N[k] else next(f for f in F[k] if f[0] == 'in' and decisive(f) < 5)
        return s, 4, (f'{n[1]}  {n[2]}   ({n[0]})' if N[k] else f'reads {n[2]}  {n[4]}')
    f = min(F[k], key=decisive) if F[k] else ['', '', '?', '?', '?']
    return s, min(map(decisive, F[k]), default=6), f'{f[2]}  {f[4]}    {short(f[3])[:150]}'
part = lambda k: 'programs, any T' if k[0].startswith('any') else 'programs, T <: Shape' if re.match(r'Shape\d', k[0]) else k[0]
COMP = ['Uncertain', 'RingBuffers', 'SortedMaps', 'Numerics', 'TextTables', 'Lab']
PORT = ['TableCore', 'CSVCore', 'PlotCore', 'Backend', 'TraitArrayTools', 'ODECore']
G = {k: group(k) for k in M}; exported = lambda k: any(m['where'] == 'exported' for m in M[k])
number = lambda k: bool(re.search(r'<:(\w+\.)*(FloatLike|IntegerLike|Arithmetic|StateNumber|WideNumber|RealNumber|Real|Number)', ' '.join(m['names'] for m in M[k])))
def row(name, ks):
    n = collections.Counter(G[k][0] for k in ks); t, o = n['takes'], n['one']
    print(f'| {name} | {len(ks)} | {n["alone"]} | {n["refused"]} | {t} | {o} | {f"{100*o/(t+o):.0f} %" if t + o else ""} |')
print('| Where | Methods that name a variable | no call gives a union | read at its callers only | take a union | need one type | share |\n|---|---|---|---|---|---|---|')
for m in PORT + COMP: row(m, [k for k in M if k[0] == m])
mods = [k for k in M if k[0] in PORT + COMP]
row('**twelve modules**', mods); row('- exported', [k for k in mods if exported(k)]); row('- internal', [k for k in mods if not exported(k)])
row('- with a number bound', [k for k in mods if number(k)]); row('- with no number bound', [k for k in mods if not number(k)])
for p in ('programs, any T', 'programs, T <: Shape'):
    row(p, [k for k in M if part(k) == p])
    if p == 'programs, any T': row('- with a number bound', [k for k in M if part(k) == p and number(k)]); row('- with no number bound', [k for k in M if part(k) == p and not number(k)])
print(f'\n{X} programs are refused as shipped.\n')
print('| Kind of line | twelve modules: exported | internal | programs, any T | programs, T <: Shape | one example |\n|---|---|---|---|---|---|')
for c, name in enumerate(CLASSES):
    ks = [k for k in M if G[k][0] == 'one' and G[k][1] == c]
    cnt = lambda f: sum(1 for k in ks if f(k))
    ex = sorted(ks, key=lambda k: (k not in mods, k))
    print(f'| {name} | {cnt(lambda k: k in mods and exported(k))} | {cnt(lambda k: k in mods and not exported(k))} | {cnt(lambda k: part(k) == "programs, any T")} | {cnt(lambda k: part(k) == "programs, T <: Shape")} | {(ex[0][0] + " `" + ex[0][2] + "`: " + G[ex[0]][2][:150]) if ex else ""} |')
if R:
    print('\nEach program called at a union of two types under its bound (both orders), beside what the check says:\n')
    for (s, r), n in sorted(collections.Counter((G[k][0], v) for k, v in R.items()).items()): print(f'- {s}, {r}: {n}')
    print('\nNeeds one type by the check, and gives a value there, by kind of line:\n')
    for c, n in sorted(collections.Counter(G[k][1] for k, v in R.items() if G[k][0] == 'one' and v == 'value').items()): print(f'- {CLASSES[c]}: {n}')
one = [k for k in M if G[k][0] == 'one']
print('\nAll that need one type, of the twelve modules:\n')
for k in sorted(k for k in one if k in mods): print(f'- {k[0]} {k[1]} `{k[2]}` ({"exported" if exported(k) else "internal"}; {M[k][0]["names"]}): {CLASSES[G[k][1]]}: {G[k][2][:220]}')
if len(sys.argv) > 2:
    random.seed(int(sys.argv[2])); print(f'\nDrawn at random (seed {sys.argv[2]}):\n')
    for k in random.sample(sorted(k for k in one if k in mods), int(sys.argv[3])): print(f'- {k[0]} {k[1]} `{k[2]}`: {CLASSES[G[k][1]]}: {G[k][2]}')
