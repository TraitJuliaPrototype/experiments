# ne9: the packages (Y…) of the cases on constants (cases-ne9.jl): a result Julia types at a constant the caller knows rests on
# code that its result at the types does not name (`kk`: more methods than Julia's limit at the types, one at the constant).
#     python3 mkpkgs-ne9.py <dir>
import os, sys, uuid
D = sys.argv[1]; NS = uuid.UUID('7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14')
def uid(n): return str(NS) if n == 'TraitWorld' else str(uuid.uuid5(NS, n))
P = {}
def pk(name, src, deps=('YPl',), checked=True):
    head = 'using TraitWorld' + ''.join(f', {d}' for d in deps) + '\n@enforce_fully_typed @trait_module\n' if checked else ''.join(f'using {d}\n' for d in deps)
    P[name] = (f'module {name}\n{head}{src}\nend\n', list(deps) + (['TraitWorld'] if checked else []))
MANY = lambda f: ' '.join(f'{f}(x::{t}) = {i};' for i, t in enumerate(('String', 'Symbol', 'Char', 'Float64', 'Bool')))
pk('YPl', f'''export N1, N2, N3, N4, N5, N6, N7, N8, N9, T1, Rq, IX, FLD
const REF = Ref{{Any}}("s")
const TBL = Ref{{Any}}(1)
const IX = 1; const FLD = :n
{MANY("kk")} kk(x::Int) = low(x)
low(x) = 1
{MANY("k2")} k2(x::Int) = 1
{MANY("kp")} kp(x::Int) = throw(ArgumentError(string("on purpose ", REF[])))
{MANY("ka")} ka(x::Int) = asserted(x)
Base.@assume_effects :foldable asserted(x::Int) = getfield(TBL, :x)
struct N1; x::Int; end; struct N2; x::Int; end; struct N3; x::Int; end; struct N4; x::Int; end; struct N5; x::Int; end
struct N6; x::Int; end; struct N7; x::Int; end; struct N8; x::Int; s::String; end; struct N9; x::Int; end
Base.getindex(h::N1, i::Int) = kk(i == 1 ? 1 : REF[])
Base.getindex(h::N2, i::Int) = k2(i == 1 ? 1 : REF[])
Base.getindex(h::N3, i::Int) = kp(i == 1 ? 1 : REF[])
Base.getindex(h::N4, i::Int) = ka(i == 1 ? 1 : REF[])
Base.getproperty(h::N5, s::Symbol) = s === :a ? kk(1) : s === :x ? getfield(h, :x) : kk(REF[])
Base.@constprop :aggressive Base.sum(h::N6; dim::Symbol) = kk(dim === :n ? 1 : REF[])
Base.get(h::N7, s::Symbol, d::Int) = s === :n ? d : string(d)
struct T1; x::Int; end
Base.convert(::Type{{T1}}, x::Int) = T1(x)
mutable struct Rq; n::T1; s::String; end
low1(x) = 1; bad1(x::String) = 1; inv1(x::N1) = low1(x.x); inv2(x::N1, i::Int) = low1(i == 1 ? x.x : REF[])
Base.isless(a::N9, b::N9)::Bool = low1(a.x) == 1''', (), checked=False)
def e(name, T, expr, pre='', deps=('YPl',)): pk(name, f'export e\n{pre}\ne(h::{T})::Int = h.x > 9 ? ({expr}) : 1', list(deps))
e('Y1', 'N1', 'h[1]')                                     # an index
e('Y2', 'Union{N1,N2}', 'h[1]')                           # a call two methods take
e('Y3', 'N3', '(h[1]; 2)')                                # the raise rule: a raise on purpose at the constant
e('Y4', 'N4', 'h[1]')                                     # evaluated at the constant: a method that asserts its effects
e('Y5', 'N5', 'h.a')                                      # a property's name
e('Y6', 'N6', 'sum(h; dim = :n)')                         # a keyword
pk('Y7', 'export e\nfunction e(r::Rq, x::Int)::Int\n    x > 9 && (r.n = x)\n    return 1\nend')                    # a field written: the conversion to the field's type (380)
pk('Y8', 'export e\nfunction e(r::Rq, y::Union{Int,T1})::Int\n    r.n = y\n    return 1\nend')   # the same at a split
e('Y9', 'N1', 'h[I]', 'const I = 1')                      # a constant of the package's own
e('Y10', 'N7', 'get(h, FLD, 2)')                          # a constant of another package's
e('Y11', 'N1', 'pick(h, 1)', 'pick(h::N1, i::Int) = h[i]')     # the constant given to an own helper
e('Y12', 'N1', 'h[first((1, h))]')                        # the constant is a result at a constant
e('Y13', 'N1', '(invoke(YPl.inv1, Tuple{N1}, h); 2)')          # invoke: every run raises, or none
e('Y14', 'N1', '(invoke(YPl.inv2, Tuple{N1,Int}, h, 1); 2)')   # the same at a constant
e('Y15', 'N9', '(isless((h, 1), (h, 2)); 2)')                  # a declared function of Julia's: its method's raise
from stands import stands
stands(P, 'YPl')
for n, (src, deps) in P.items():
    os.makedirs(f'{D}/{n}/src', exist_ok=True)
    open(f'{D}/{n}/Project.toml', 'w').write(f'name = "{n}"\nuuid = "{uid(n)}"\nversion = "0.1.0"\n' + ('\n[deps]\n' + ''.join(f'{d} = "{uid(d)}"\n' for d in deps) if deps else ''))
    open(f'{D}/{n}/src/{n}.jl', 'w').write(src)
print(' '.join(P))
