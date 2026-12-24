# ne8b: the packages (V…) of the review's cases (cases-review.jl; from ../ne8b-review on `ne8-review`), and the two cases of a dropped
# question (at the end), beside RDep, RPl, RAdd and ROpD of mkpkgs.py.   python3 mkpkgs-review.py <dir>
import os, sys, uuid
D = sys.argv[1]; NS = uuid.UUID('7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14')
def uid(n): return str(NS) if n == 'TraitWorld' else str(uuid.uuid5(NS, n))
P = {}
def pk(name, src, deps=(), checked=True):
    head = 'using TraitWorld' + ''.join(f', {d}' for d in deps) + '\n@enforce_fully_typed @trait_module\n' if checked else ''.join(f'using {d}\n' for d in deps)
    P[name] = (f'module {name}\n{head}{src}\nend\n', list(deps) + (['TraitWorld'] if checked else []))
def hx(name, expr, pre='', deps=('RPl',)):     # an entry at HT, the read on a branch
    pk(name, f'export e\n{pre}\ne(x::HT)::Int = x.x > 9 ? ({expr}) : 1', list(deps))
# 1. rule 10 at the entry: which declared signature holds the entry's own signature
pk('VDcE', 'export dec\n@declare dec(x::Base.Equatable)::Int\ndec(x::HT) = "s"', ['RPl'])
pk('VDcM', 'export dec\n@declare dec(x::Base.Equatable)::Int\ndec(x::HT) = "s"', ['RPl', 'RAdd'] )
# 2. a call at concrete types that no declared signature holds yet
pk('VDd', 'export dq2, dq3\n@declare dq2(x::Base.Equatable)::Union{Int,String}\ndq2(x) = 1\n@declare dq3(x::Base.Equatable, y::Base.Equatable)::Union{Int,String}\ndq3(x, y) = 1', ['RPl'])
hx('VDdu', 'dq2(x)', deps=('RPl', 'VDd'))
hx('VDdv', 'dq3(1, x)', deps=('RPl', 'VDd'))
# an operation of two receivers, at an open value and a value no member yet (asked first whether it is one: since stage chk2 the call
# at a type that is none is refused, finding 674)
pk('VOpT', 'export e\nfunction e(x::T, h::HT)::Int where {T <: Shp}\n    return h isa Base.Equatable ? sop(x, h) : 1\nend', ['ROpD', 'RPl'])
# 3. Base's own foldable functions and builtins, evaluated at constants
hx('VTi', 'typeintersect(HT, Base.Equatable) === Union{} ? 1 : "s"')
hx('VTj', 'typejoin(HT, Base.Equatable) === Base.Equatable ? "s" : 1')
hx('VPj', 'Base.promote_typejoin(HT, Base.Equatable) === Base.Equatable ? "s" : 1')
hx('VTe', '(Union{HT, Base.Equatable} == Base.Equatable) ? "s" : 1')
hx('VTg', '(Union{HT, Base.Equatable} === Base.Equatable) ? "s" : 1')
hx('VTt', '(Tuple{HT} <: Tuple{Base.Equatable}) ? "s" : 1')
hx('VTv', '(Vector{HT} <: Vector{<:Base.Equatable}) ? "s" : 1')
hx('VTw', '(HT isa Type{<:Base.Equatable}) ? "s" : 1')
hx('VTx', '((x,) isa Tuple{Base.Equatable}) ? "s" : 1')
hx('VTy', '([x] isa Vector{<:Base.Equatable}) ? "s" : 1')
hx('VTz', 'Core.Compiler.return_type(k, Tuple{HT}) === Int ? 1 : "s"', 'k(x) = 1\nk(x::Base.Equatable) = "s"')
hx('VMs', 'Base.morespecific(Tuple{HT}, Tuple{Base.Equatable}) ? "s" : 1')
# 4. a trait bound in a type's application, an assertion
hx('VAp', 'try; Foo{HT}; "s"; catch; 1; end', 'struct Foo{T<:Base.Equatable} end')
hx('VAs', 'try; x::Base.Equatable; "s"; catch; 1; end')
hx('VAt', '(ff(Ref(x)))', 'ff(r::Ref{<:Base.Equatable}) = "s"\nff(r) = 1')
pk('VUn', 'export e\ne(x::Union{HT,Int})::Int = x isa Base.Equatable ? (x isa Int ? 1 : "s") : 1', ['RPl'])
# 5. the notes of a frame inferred at a constant for one entry, the function an entry itself
CP = 'Base.@constprop :aggressive p(x::Int, s::Symbol) = getglobal(RDep, s)\n'
pk('VCpa', 'export e, p\n' + CP + 'e(x::Int)::Int = x > 9 ? p(x, :TAG) : 1', ['RDep'])
pk('VCpb', 'export p, e\ne(x::Int)::Int = x > 9 ? p(x, :TAG) : 1\n' + CP, ['RDep'])
pk('VCpc', 'export e, p\nBase.@constprop :aggressive p(x::Int, b::Bool) = b ? tst(x) : 2\ntst(x) = applicable(later, x) ? 1 : "s"\nlater(x::Int) = 1\ne(x::Int)::Int = x > 9 ? p(x, true) : 1')
# 6. an operation at a box, its candidates
pk('VCa', 'export e, Wd, W1\n@trait Wd begin\n    wid(s::Wd)::Union{Int,String}\nend\nstruct W1; x::Int; end\nwid(a::W1)::Int = low(a)\nlow(a) = 1\n@implement Wd W1\ne(x::Vector{Wd})::Int = length(x) > 9 ? (wid(x[1]) isa Int ? 1 : 2) : 1\ne(x::Int)::Int = x')
# 7. an operation's method with an argument of no type: the contract's signature by a membership of another package
pk('VSd', 'export Pl, pput\n@trait Pl begin\n    pput(s::Pl, n::Int)::Int\nend')
pk('VSg', 'export e, P1\nstruct P1; x::Int; end\npput(a::P1, n) = "s"\ne(x::Int)::Int = x', ['VSd'], )
pk('VSh', 'export e, P1\nimport VSd: pput\nstruct P1; x::Int; end\npput(a::P1, n)::Int = a.x + n\n@implement Pl P1\ne(x::P1, n::Int)::Int = pput(x, n)', ['VSd'])
# 8. generated functions: a membership, an assertion in the generated code
hx('VGm', 'gg(x)', '@generated gg(x) = x <: Base.Equatable ? "s" : 1')
pk('VGa', 'export e, TBL\nconst TBL = Ref{Any}(1)\n@generated look(x::Int) = :(Base.@assume_effects :foldable getfield(TBL, :x))\ne(x::Int)::Int = x > 9 ? look(3) : 1')
pk('VGb', 'export e, TBL\nconst TBL = Ref{Any}(1)\n@generated function look(x::Int)\n    Expr(:block, Expr(:meta, Expr(:purity, true, true, true, true, true, true, true, true, true, true, true)), :(getfield(TBL, :x)))\nend\ne(x::Int)::Int = x > 9 ? look(3) : 1')
# an assertion below Julia's own code, in a plain package's method; in a macro's expansion; in a closure
pk('VPa', 'export A1, AC\nconst TBL = Ref{Any}(1)\nstruct A1; x::Int; end\nBase.@assume_effects :foldable inn(h) = getfield(TBL, :x)\nBase.length(h::A1) = inn(h)\nBase.isempty(h::A1) = length(h) === 1\nconst AC = A1(3)\nBase.@assume_effects :foldable Base.iterate(h::A1) = (getfield(TBL, :x), 1)\nBase.@assume_effects :foldable Base.iterate(h::A1, s::Int) = nothing', checked=False)
pk('VAa', 'export e\ne(x::Int)::Int = x > 9 ? (length(AC) === 1 ? 1 : "s") : 1', ['VPa'])
pk('VAb', 'export e\ne(x::Int)::Int = x > 9 ? (isempty(AC) ? 1 : "s") : 1', ['VPa'])
pk('VAc', 'export e\ne(x::Int)::Int = x > 9 ? (first(AC) === 1 ? 1 : "s") : 1', ['VPa'])
pk('VAd', 'export e, TBL\nconst TBL = Ref{Any}(1)\nap(f, x) = f(x)\ne(x::Int)::Int = x > 9 ? (ap(y -> Base.@assume_effects(:foldable, getfield(TBL, :x)), 3) === 1 ? 1 : "s") : 1')
# 9. a limited recursion that ends in a refusal
pk('VLi', 'export e\nstruct Wp{T}; x::T; end\nr(x, n::Int) = n < 1 ? RDep.TAG : r(Wp(x), n - 1)\ne(x::Int)::Int = x > 9 ? r(x, x) : 1', ['RDep'])
pk('VLj', 'export e\nstruct Wp{T}; x::T; end\na(x, n::Int) = n < 1 ? later(x) : b(Wp(x), n - 1)\nb(x, n::Int) = n < 1 ? RDep.TAG : a(x, n - 1)\nlater(x) = 1\ne(x::Int)::Int = x > 9 ? a(x, x) : 1')
P['VLj'] = (P['VLj'][0].replace('using TraitWorld\n', 'using TraitWorld, RDep\n'), ['TraitWorld', 'RDep'])
# 10. mutable constants: a const field read below Julia's code, a field of an immutable constant that holds one
pk('VMu', """export e, e2, e3
mutable struct Mc; const a::Any; b::Any; end
struct Im; m::Mc; end
const I1 = Im(Mc(1, 1))
const F1 = let r = Ref{Any}(1); x -> r[]; end
const SV = Core.svec(1, 2)
e(x::Int)::Int = x > 9 ? I1.m.a : 1
e2(x::Int)::Int = x > 9 ? (F1(x) isa Int ? 1 : 2) : 1
e3(x::Int)::Int = x > 9 ? SV[1] : 1""")
# 11. effects read by the entry's own code
pk('VEf', 'export e\nown(x) = 1\ne(x::Int)::Int = x > 9 ? (Base.infer_effects(own, (Int,)).nothrow ? 1 : "s") : 1')
pk('VEx', 'export e\nown(x) = x\ne(x::Int)::Int = x > 9 ? (try; own(x); catch err; err isa ErrorException ? "s" : 1; end) : 1')
pk('VEy', 'export e\nown(x) = x > 100 ? throw(DivideError()) : x\ne(x::Int)::Int = x > 9 ? (try; own(x); catch err; err isa DivideError ? 1 : "s"; end) : 1')
# 12. a public name; an operator from Base shadowed later; a name imported by a `using` that a later package's export makes ambiguous
pk('VPu', 'export e\ne(x::Int)::Int = x > 9 ? RDep.low(x) : 1', ['RDep'])
pk('VSn', 'export e\nmodule Q; end\nusing .Q\ne(x::Int)::Int = x > 9 ? one(x) : 1')
# 13. a type's constructor, a field's type parameter, a convert at a declared field
pk('VCv', 'export e\nstruct Hd; x::HT; end\nmutable struct Md; v::Int; end\nBase.convert(::Type{HT}, x::Int) = HT(x)\ne(x::Int)::Int = x > 9 ? Hd(x).x.x : 1', ['RPl'])
pk('VKw', 'export e\nkf(x; k = 1) = k\ne(x::Int)::Int = x > 9 ? kf(x; k = 2) : 1')
pk('VCb', 'export e\nstruct Fn; x::Int; end\n(f::Fn)(y) = 1\ne(x::Int)::Int = x > 9 ? Fn(x)(1) : 1')
pk('VTf', 'export e\nstruct Tf{T}; x::T; end\nTf(x::Int) = Tf{Int}(x)\ne(x::Int)::Int = x > 9 ? Tf(x).x : 1')
# 14. an entry of a set and a type: a box at the plain type
pk('VBx', 'export e\ne(x::Base.Equatable)::Int = x isa HT ? "s" : 1', ['RPl'])
pk('VBy', 'export e\nh(x) = 1\nh(x::HT) = "s"\ne(x::Base.Equatable)::Int = h(x)', ['RPl'])
pk('VBz', 'export e\nh(x) = 1\nfunction e(x::T, y::HT)::Int where {T<:Base.Equatable}\n    return y isa T ? 1 : h(x)\nend', ['RPl'])
# --- second round
# 15. the first four with the membership there from the start and taken away later: folds to true
def rx(name, expr, pre=''): hx(name, expr, pre, deps=('RPl', 'RAdd'))
rx('VRi', 'typeintersect(HT, Base.Equatable) === HT ? 1 : "s"')
rx('VRj', 'typejoin(HT, Base.Equatable) === Base.Equatable ? 1 : "s"')
rx('VRt', '(Tuple{HT} <: Tuple{Base.Equatable}) ? 1 : "s"')
rx('VRv', '(Vector{HT} <: Vector{<:Base.Equatable}) ? 1 : "s"')
rx('VRw', '(HT isa Type{<:Base.Equatable}) ? 1 : "s"')
rx('VRx', '((x,) isa Tuple{Base.Equatable}) ? 1 : "s"')
rx('VRy', '([x] isa Vector{<:Base.Equatable}) ? 1 : "s"')
rx('VRg', '(Union{HT, Base.Equatable} === Base.Equatable) ? 1 : "s"')
rx('VRp', 'try; Foo{HT}; 1; catch; "s"; end', 'struct Foo{T<:Base.Equatable} end')
rx('VRa', 'try; x::Base.Equatable; 1; catch; "s"; end')
rx('VRn', 'try; Bx(x); 1; catch; "s"; end', 'struct Bx; v::Base.Equatable; Bx(x::HT) = new(x); end')
rx('VRh', 'try; push!(Base.Equatable[], x); 1; catch; "s"; end')
rx('VRf', 'try; setfield!(Mf(x), :v, x); 1; catch; "s"; end', 'mutable struct Mf; v::Base.Equatable; Mf(x::HT) = new(x); end')
rx('VRm', 'gg(x)', '@generated gg(x) = x <: Base.Equatable ? 1 : "s"')
hx('VNn', 'try; Bx(x); "s"; catch; 1; end', 'struct Bx; v::Base.Equatable; Bx(x::HT) = new(x); end')
hx('VNt', 'tq(Foo, HT)', 'struct Foo{T<:Base.Equatable} end\ntq(::Type{F}, ::Type{T}) where {F, T} = try; F{T}; "s"; catch; 1; end')
hx('VNc', 'try; Foo{HT}(); "s"; catch; 1; end', 'struct Foo{T<:Base.Equatable} end')
# 16. rule 10 at the entry, beside a method that covers the declaration, and another entry that passes
pk('VDcF', 'export dec, okk\n@declare dec(x::Base.Equatable)::Int\ndec(x::Base.Equatable) = 1\ndec(x::HT) = "s"\nokk(x::Int)::Int = x', ['RPl'])
pk('VDcG', 'export dg\nfunction dg(x::T)::Int where {T <: Base.Equatable}\n    return dec(x)\nend', ['VDcF'])
# 17. a function declared later, its call at an open value; the module's own and another's
pk('VDe', 'export undt\nundt(x) = 1')
pk('VOd', 'export e\nh(x) = 1\nfunction e(x::T)::Int where {T <: Base.Equatable}\n    return h(x)\nend')
pk('VOe', 'export e\nfunction e(x::T)::Int where {T <: Base.Equatable}\n    return undt(x)\nend', ['VDe'])
pk('VOf', 'export e\nh(x) = 1\ne(x::Int)::Int = h(x)')
# 18. a function value known by a Callable set: its argument's membership
pk('VCl', 'export e\nfunction e(f::F, x::HT)::Int where {F <: Callable{Tuple{Base.Equatable}, Int}}\n    return f(x)\nend', ['RPl', 'RAdd'])
# 19. a frame of the entry's own that asserts, its generated code apart: the asserted call below another own frame
pk('VGc', 'export e, TBL\nconst TBL = Ref{Any}(1)\n@generated look(x::Int) = :(Base.@assume_effects :foldable getfield(TBL, :x))\nmid(x) = look(x)\ne(x::Int)::Int = x > 9 ? (mid(3) === 1 ? 1 : "s") : 1')
pk('VGd', 'export look, TBL\nconst TBL = Ref{Any}(1)\n@generated look(x) = :(Base.@assume_effects :foldable getfield(TBL, :x))', checked=False)
pk('VGe', 'export e\ne(x::Int)::Int = x > 9 ? (look(3) === 1 ? 1 : "s") : 1', ['VGd'])
# --- third round
# 20. a declared signature that holds the call once an argument joins its set: the module's own function at an open value,
# another package's at concrete types, whose declared result is another than Julia's own
pk('VOw', 'export e\n@declare h(x::Base.Equatable, y::Base.Equatable)::Union{Int,String}\nh(x, y) = 1\nfunction e(x::T, y::HT)::Int where {T <: Base.Equatable}\n    return h(x, y)\nend', ['RPl'])
pk('VDk', 'export dk\n@declare dk(x::Base.Equatable)::Int\ndk(x::Base.Equatable) = 1\ndk(x::HT) = "s"', ['RPl'])
pk('VDl', 'export e\ne(x::HT)::String = x.x > 9 ? dk(x) : "a"', ['RPl', 'VDk'])
# 21. a trait bound in an application, in a constructor call, no `try`: the entry's other branch
hx('VAq', 'mkf(x)', 'struct Fq{T<:Base.Equatable}; x::T; end\nmkf(x::T) where {T} = isq(Fq{T}) ? "s" : 1\nisq(::Type) = true')
pk('VAr', 'export e\nstruct Fr{T<:Base.Equatable}; x::T; end\ne(x::HT)::Int = x.x > 9 ? (Fr{HT}(x); "s") : 1', ['RPl'])
# --- ne8b: a question that decides alone. `meet`: a bound met with a
# type of the bound's family at a set (`AbP{HT}` with `Cc{<:Base.Equatable}`): empty until HT is a member, and never a subtype. `passed`: a function of WPa
# at WPb's method, whose own package's pass stands when WPa's ends
pk('WMt', 'export e, mk\nabstract type AbP{A} end\nstruct Cc{A} <: AbP{A}; x::Int; end\nconst CE = Cc{<:Base.Equatable}\nonly9(x::String) = 1\nmk(n::Int) = Cc{HT}(n)\nfunction e(v::T) where {T <: AbP{HT}}\n    return v isa CE ? (v.x > 9 ? only9(1) : 2) : 1\nend', ['RPl'])
pk('WPa', 'export pf, po\npf(x::Int) = 1\nhh(x) = 1\npo(x::Int)::Int = hh(x)')
pk('WPb', 'export PA\nstruct PA; x::Int; end\nWPa.pf(x::PA) = 2', ['WPa'])
pk('WPc', 'export e\ne(x::Int)::Int = x > 9 ? pf(PA(x)) : 1', ['WPa', 'WPb'])
from stands import stands
stands(P, 'VPa', 'VGd')
for n, (src, deps) in P.items():
    os.makedirs(f'{D}/{n}/src', exist_ok=True)
    open(f'{D}/{n}/Project.toml', 'w').write(f'name = "{n}"\nuuid = "{uid(n)}"\nversion = "0.1.0"\n' + ('\n[deps]\n' + ''.join(f'{d} = "{uid(d)}"\n' for d in deps) if deps else ''))
    open(f'{D}/{n}/src/{n}.jl', 'w').write(src)
print(' '.join(P))
