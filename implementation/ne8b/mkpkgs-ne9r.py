# ne9-review: the packages (Z…) of cases-ne9r.jl: a result at a constant that rests on what no result at the types names, by each kind of
# question; and a constant an entry gives to another entry (whose notes its own check starts anew).     python3 mkpkgs-ne9r.py <dir>
import os, sys, uuid
D = sys.argv[1]; NS = uuid.UUID('7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14')
def uid(n): return str(NS) if n == 'TraitWorld' else str(uuid.uuid5(NS, n))
P = {}
def pk(name, src, deps, checked=True, tw=None):
    head = 'using TraitWorld' + ''.join(f', {d}' for d in deps) + '\n@enforce_fully_typed @trait_module\n' if checked else ('using TraitWorld\n' if tw else '') + ''.join(f'using {d}\n' for d in deps)
    P[name] = (f'module {name}\n{head}{src}\nend\n', list(deps) + (['TraitWorld'] if checked or tw else []))
MANY = lambda f: ' '.join(f'{f}(x::{t}) = {i};' for i, t in enumerate(('String', 'Symbol', 'Char', 'Float64', 'Bool')))
KINDS = dict(M='x.x isa Base.Equatable ? 1 : 1')
bodies = {   # what the constant path runs at `x::A<i>` (x.x::Int)
  1: 'low(x.x)', 2: 'x isa Base.Equatable ? bad(x.x) : 1', 3: 'only8(GTAG)', 4: 'invoke(low, Tuple{Any}, x.x)', 5: 'applicable(later, x) ? bad(x.x) : 1',
  6: 'two(x.x, x.x)', 7: 'del(x.x)', 8: 'x isa Base.Equatable ? 1 : bad(x.x)', 9: 'hasmethod(later, Tuple{A9}) ? bad(x.x) : 1'}
src = '''const REF = Ref{Any}("s"); const GTAG = "s"
low(x) = 1; bad(x::String) = 1; only8(x::String) = 1; later(x::String) = 1; two(x::Int, y) = 1; two(x, y::String) = 2; del(x::Int) = 1
''' + MANY('kk') + '\n'
for i, b in bodies.items():
    src += f'struct A{i}; x::Int; end; export A{i}\nkk(x::A{i}) = {b}\nBase.getindex(h::A{i}, i::Int) = kk(i == 1 ? h : REF[])\n'
src += 'Base.:(==)(a::A8, b::A8)::Bool = a.x == b.x; Base.hash(a::A8, h::UInt)::UInt = hash(a.x, h)\n'
pk('ZPl', src, (), checked=False)
pk('ZAdd', '@implement Base.Equatable A8', ('ZPl',), checked=False, tw=True)
pk('ZPir', 'ZPl.low(x::Int) = ZPl.bad(x)', ('ZPl',), checked=False)
for i in bodies: pk(f'Z{i}', f'export e\ne(h::A{i})::Int = h.x > 9 ? (h[1]; 2) : 1', ('ZPl', 'ZAdd') if i == 8 else ('ZPl',))
# an entry `o` that passes at its types, and one that calls it at a constant: named before it and after it
O = 'o(h::A1, i::Int)::Int = (h[i]; 1)\n'
pk('ZE1', f'export a, o\na(h::A1)::Int = h.x > 9 ? o(h, 1) : 1\n{O}', ('ZPl',))
pk('ZE2', f'export o, z\n{O}z(h::A1)::Int = h.x > 9 ? o(h, 1) : 1', ('ZPl',))
pk('ZE3', f'export a, o\na(h::A1)::Int = h.x > 9 ? k(h) : 1\nk(h::A1)::Int = o(h, 1)\n{O}', ('ZPl',))
from stands import stands
stands(P, 'ZPl')
for n, (src, deps) in P.items():
    os.makedirs(f'{D}/{n}/src', exist_ok=True)
    open(f'{D}/{n}/Project.toml', 'w').write(f'name = "{n}"\nuuid = "{uid(n)}"\nversion = "0.1.0"\n' + ('\n[deps]\n' + ''.join(f'{d} = "{uid(d)}"\n' for d in deps) if deps else ''))
    open(f'{D}/{n}/src/{n}.jl', 'w').write(src)
print(' '.join(P))
