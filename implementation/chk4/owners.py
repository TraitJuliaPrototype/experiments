# path.sh's log: each entry that does not pass, under the first of the causes below that it has (a value typed `Any` fails wherever it goes: what follows
# from a cause is not counted).   owners.py <log> [-v]
import sys, re, collections
CAUSES = [  # (whose, what, a pattern over "<file>:<line> <kind>: <text>")
 ('port', "a call of Cairo's or another plain package's: `@assume` or a fully typed shim", r'Graphics\.|Cairo|CairoContext'),
 ('port', "a field typed `Callable` given an untyped function (`convert(Callable, ::Any)`, 671; the callbacks' `new`)", r'Type\{Callable\}, Any|core\.jl:(668|684|701|743|745|747)\b'),
 ('check', 'a field read off a box: the library\'s `_field_type_at` at open parameters', r'_field_type_at'),
 ('design', 'the fields of an open schema asked by reflection (756)', r'fieldnames|reflection on a type object'),
 ('port', 'a keyword whose declared type excludes what a caller may give', r'a keyword outside its declared type'),
 ('Base', 'no declaration states `Float64(x)`, `Int(x)` or `convert` to a number at an open value', r'Type\{(Float64|Int64)\}(, | at)(S|TraitWorld\.\S*Opaque|an open)|convert\), Type\{(Float64|Int64)\}|typeof\(convert\) at an open'),
 ('Base', 'no declaration states `string(x)`', r'typeof\(string\) at an open'),
 ('Base', 'no declaration states `getindex`, `length`, `iterate`, `getproperty` at an open value', r'undeclared typeof\((getindex|length|iterate|getproperty|setindex!|size|eachindex|copy|similar)\) at an open'),
 ('Base', 'no declaration states the arithmetic at an open value', r'undeclared typeof\((\+|-|\*|/|min|max|sqrt|abs|zero|one|<|<=|muladd|\^|.*literal_pow)\) at an open'),
 ('port', "a condition declared `BoolLike`", r'BoolLike'),
 ('check', 'an arm under a concrete struct (`_enter_callback!`, `core_problem`): no stand-in stands under it', r'no stand-in stands under'),
 ('port', "the package's own function at `Any` with several methods", r"module's own function"),
 ('check', "no check signature: `where {L}` at `Newton{L}`, whose struct bounds `L`, without that bound (781)", r'a check signature \(\)'),
 ('check', "dispatch on another variable's family (`_enter_callback!(::EnteredCallbacks{U,T,P}, cb)`): an arm that no stand-in stands under", r'variables of a method at'),
 ('port', "an untyped keyword or argument of a constructor or of a core function (`Newton(; tol)`, `core_rhs!`)", r'Newton\}, |core_rhs!|core_jacobian!'),
 ('port', "a function of a plain package or one in no fully typed mode (`TraitArrayTools`, `getsystem`)", r"another package's undeclared function"),
 ('Base', "`any` of a function at a vector of boxes leaves its calls to dispatch: no declaration states it", r'leaves a call to dispatch'),
 ('port', "an obligation on another package of the path that does not pass whole", r'obligation on another package'),
]
seen = collections.OrderedDict(); cur = None
for l in open(sys.argv[1]):
    c = l.rstrip('\n').split('\t')
    if c[0] == 'V': cur = (c[1], c[2], c[4], c[5]) if c[3] != 'pass' else None; cur and seen.setdefault(cur, [])
    elif c[0] == 'F' and cur: seen[cur].append(f'{c[2]} {c[1]}: {c[3]}')
n = collections.defaultdict(list)
for e, fs in seen.items():
    k = next(((w, t) for w, t, p in CAUSES if any(re.search(p, f) for f in fs)), ('?', 'other'))
    n[(e[0],) + k].append(e)
for k, es in sorted(n.items(), key=lambda x: (x[0][0], -len(x[1]))):
    print(f'| {k[0]} | {len(es)} | {k[1]} | {k[2]} |')
    if '-v' in sys.argv or k[1] == '?':
        for e in es: print('     ', e[1], e[2], '|', ' || '.join(f[:150] for f in seen[e][:4]))
