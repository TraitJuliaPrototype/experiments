# ne8b: writes the probe packages (small, one hole each) into <dir>: those of ../ne8-review, and this stage's below them.
#     python3 mkpkgs.py <dir>
import os, sys, uuid
D = sys.argv[1]; NS = uuid.UUID('7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14'); TWU = str(NS)
def uid(n): return TWU if n == 'TraitWorld' else str(uuid.uuid5(NS, n))
P = {}
def pk(name, src, deps=(), checked=True, warn=False):
    head = 'using TraitWorld' + ''.join(f', {d}' for d in deps) + '\n@' + ('warn_not_fully_typed' if warn else 'enforce_fully_typed') + ' @trait_module\n' if checked else ''.join(f'using {d}\n' for d in deps)
    P[name] = (f'module {name}\n{head}{src}\nend\n', list(deps) + (['TraitWorld'] if checked else []))
def raw(name, src, deps): P[name] = (src, deps)

# a checked dependency; its undeclared entries pass whatever they return
pk('RDep', '''export TAG, EXPT, mid, tagm, gent
const TAG = 1
const EXPT = 1
module Sub; const X = 1; end
low(x) = x
mid(x::Int) = low(x)
tagm(x::Int) = TAG
@generated gent(x::Int) = GlobalRef(RDep, :TAG)
struct S; x::Int; end''')
# a plain package: Base's functions at its own types, each resting on one kind of thing
PL = '''export HT, H1, H2, H3, H4, H5, H6, H7, H8
struct HT; x::Int; end
struct H1; x::Int; end; struct H2; x::Int; end; struct H3; x::Int; end; struct H4; x::Int; end
struct H5; x::Int; end; struct H6; x::Int; end; struct H7; x::Int; end; struct H8; x::Int; end
module Sub; const PT = 1; end
const PT = 1
Base.length(h::H1) = PT
Base.length(h::H2) = Sub.PT
@generated Base.length(h::H3) = GlobalRef(@__MODULE__, :PT)
later(x::String) = 1
Base.length(h::H4) = applicable(later, h) ? "s" : 1
h5(x) = 1; h5(x::String) = 2
Base.length(h::H5) = invoke(h5, Tuple{Any}, h)
Base.length(h::H6) = getglobal(Sub, :PT)
Base.length(h::H7) = h isa Base.Equatable ? "s" : 1
inner(x) = 1
Base.length(h::H8) = inner(h)'''
pk('RPl', PL, checked=False)
pk('RPp', PL + '\nfor H in (H1, H2, H3, H4, H5, H6, H7, H8); precompile(length, (H,)); end', checked=False)
for i in range(1, 9):
    pk(f'RL{i}', f'export ln\nln(h::H{i})::Int = h.x > 9 ? length(h) : 1', ['RPl'])
    pk(f'RM{i}', f'export ln\nln(h::H{i})::Int = h.x > 9 ? length(h) : 1', ['RPp'])
# tests by methods and invoke, at concrete types, in the entry's own code
pk('RApp', 'export e\nlater(x::Int) = 1\ne(x::Int)::Int = x > 9 ? (applicable(later, x) ? 1 : "s") : 1')
pk('RAppB', 'export e\ne(x::HT)::Int = x.x > 9 ? (applicable(length, x) ? "s" : 1) : 1', ['RPl'])
pk('RHas', 'export e\ne(x::HT)::Int = x.x > 9 ? (hasmethod(length, Tuple{HT}) ? "s" : 1) : 1', ['RPl'])
pk('RInv', 'export e\nh(x) = 1\nh(x::String) = 2\ne(x::Int)::Int = x > 9 ? invoke(h, Tuple{Any}, x) : 1')
pk('RInvD', 'export e\ne(x::Int)::Int = x > 9 ? invoke(RDep.low, Tuple{Any}, x) : 1', ['RDep'])
# memberships
pk('RIsa', 'export e\ne(x::HT)::Int = x.x > 9 ? (x isa Base.Equatable ? "s" : 1) : 1', ['RPl'])
pk('RSubt', 'export e\ne(x::HT)::Int = x.x > 9 ? ((HT <: Base.Equatable) ? "s" : 1) : 1', ['RPl'])
pk('RMem', 'export e\ng(x) = 1\ng(x::Base.Equatable) = "s"\ne(x::HT)::Int = x.x > 9 ? g(x) : 1', ['RPl'])
# globals
pk('RGetp', 'export e\ne(x::Int)::Int = x > 9 ? RDep.TAG : 1', ['RDep'])
pk('RGetg', 'export e\ne(x::Int)::Int = x > 9 ? getglobal(RDep, :TAG) : 1', ['RDep'])
pk('RSubp', 'export e\ne(x::Int)::Int = x > 9 ? RDep.Sub.X : 1', ['RDep'])
pk('RImp', 'export e\ne(x::Int)::Int = x > 9 ? TAG : 1', ['RDep'])
raw('RImx', 'module RImx\nusing TraitWorld, RDep\nusing RDep: EXPT as QQ\n@enforce_fully_typed @trait_module\nexport e\ne(x::Int)::Int = x > 9 ? QQ : 1\nend\n', ['TraitWorld', 'RDep'])
pk('RFnp', 'export e\ne(x::Int)::Int = x > 9 ? RDep.mid(x) : 1', ['RDep'])
pk('RGl', 'export e\nglobal cnt::Int = 1\ne(x::Int)::Int = x > 9 ? cnt : 1')
pk('RStr', 'export e\nstruct S; x::Int; end\ne(x::Int)::Int = x > 9 ? S(x).x : 1')
# generated functions
pk('RGen', 'export e\n@generated g(x::Int) = GlobalRef(RDep, :TAG)\ne(x::Int)::Int = x > 9 ? g(x) : 1', ['RDep'])
pk('RGeo', 'export e\nconst C = 1\n@generated g(x::Int) = :(C)\ne(x::Int)::Int = x > 9 ? g(x) : 1')
pk('RGo', 'export e\ne(x::Int)::Int = x > 9 ? gent(x) : 1', ['RDep'])
# chains: the middle package's verdict ends and passes again, with another result
pk('RC2', 'export e\ne(x::Int)::Int = x > 9 ? mid(x) : 1', ['RDep'])
pk('RC2b', 'export up2\nup2(x::Int) = mid(x)', ['RDep'])
pk('RC3', 'export e\ne(x::Int)::Int = x > 9 ? up2(x) : 1', ['RC2b'])
pk('RCt', 'export e\ne(x::Int)::Int = x > 9 ? tagm(x) : 1', ['RDep'])
pk('RPir', 'import RDep\nRDep.low(x::Int) = "s"', ['RDep'], checked=False)
pk('RIni', '__init__() = (@eval RDep const TAG = "s"; nothing)', ['RDep'], checked=False)
# the entry's own function at another module's method; a lookup in the `could` mode
pk('RFor', 'export e\nclassify(x) = 1\ne(x::Int)::Int = x > 9 ? classify(x) : 1')
pk('RCo', 'export e\nhelper(x) = 1\nfunction e(x::Vector{T})::Int where {T <: Base.Equatable}\n    return length(x) > 9 ? helper(x) : 1\nend')
# a member's own method below an entry at the trait, there from the start
# (in warn mode: the entry is refused by its own check, finding 418)
pk('RBox', 'export e\nstruct M; x::Int; end\nBase.:(==)(a::M, b::M)::Bool = a.x == b.x\nBase.hash(a::M, h::UInt)::UInt = hash(a.x, h)\n@implement Base.Equatable M\nhelper(x) = 1\nhelper(x::M) = "s"\nfunction e(x::T)::Int where {T <: Base.Equatable}\n    return helper(x)\nend', warn=True)
# lookups: an ambiguity, a keyword call, a splat, reflection
pk('RAmb', 'export e\nam(x::Int, y) = 1\ne(x::Int)::Int = x > 9 ? am(x, x) : 1')
pk('RSpl', 'export e\nam(x, y) = 1\ne(x::Int)::Int = x > 9 ? am((x, x)...) : 1')
pk('RRt', 'export e\nlow(x) = 1\ne(x::Int)::Int = x > 9 ? (Core.Compiler.return_type(low, Tuple{Int}) === Int ? 1 : "s") : 1')
pk('RPo', 'export e\ne(x::HT)::Int = x.x > 9 ? (Base.promote_op(length, HT) === Union{} ? 1 : "s") : 1', ['RPl'])
# a constant replaced while the package's own image is written, after its submodule's check
raw('ROwn', '''module ROwn
module Inner
using TraitWorld
@enforce_fully_typed @trait_module
export e
const C1 = 1
e(x::Int)::Int = x > 9 ? C1 : 1
end
Core.eval(Inner, :(const C1 = "s"))
end
''', ['TraitWorld'])
# two checked submodules: the first refused (warn mode), the second passes and reads the first's refused entry at Int
raw('RTwo', '''module RTwo
module A
using TraitWorld
@warn_not_fully_typed @trait_module
export fa
nom(x::Int) = 2
fa(x) = nom(x)
end
module B
using TraitWorld, ..A
@enforce_fully_typed @trait_module
export fb
fb(x::Int)::Int = A.fa(x)
end
end
''', ['TraitWorld'])
# one module: an internal method read at Int only
pk('RHid', 'export e\nnom(x::Int) = 2\nhid(x) = nom2(x) ? 1 : nom(x)\nnom2(x)::Bool = true\ne(x::Int)::Int = hid(x)')
# a third level whose entry leaves an obligation to RC2's (interrupt.jl)
raw('RC3c', 'module RC3c\nusing TraitWorld\nimport RC2\n@enforce_fully_typed @trait_module\nexport t\nt(x::Int)::Int = x > 9 ? RC2.e(x) : 1\nend\n', ['TraitWorld', 'RC2'])
# declared signatures, added or changed later
pk('RDc', 'export dec, und\n@declare dec(x)::Int\ndec(x) = 1\nund(x::Int) = 1')
pk('RDcu', 'export e\ne(x::Int)::Int = x > 9 ? dec(x) : 1', ['RDc'])
pk('RDcv', 'export e\ne(x::Int)::Int = x > 9 ? und(x) : 1', ['RDc'])
# another package's method and membership, no session's edit: RAdd; and packages checked while they are precompiled, whose
# entry takes the kept pass of RIsa or RAppB with RAdd loaded
raw('RAdd', 'module RAdd\nusing TraitWorld, RPl\nusing RPl: HT\nBase.length(x::HT) = 1\nBase.:(==)(a::HT, b::HT)::Bool = a.x == b.x\nBase.hash(a::HT, h::UInt)::UInt = hash(a.x, h)\n@implement Base.Equatable HT\nend\n', ['TraitWorld', 'RPl'])
raw('RBkI', 'module RBkI\nusing TraitWorld, RPl, RIsa, RAdd\nusing RPl: HT\n@enforce_fully_typed @trait_module\nexport k\nk(x::HT)::Int = e(x)\nend\n', ['TraitWorld', 'RPl', 'RIsa', 'RAdd'])
raw('RBkA', 'module RBkA\nusing TraitWorld, RPl, RAppB, RAdd\nusing RPl: HT\n@enforce_fully_typed @trait_module\nexport k\nk(x::HT)::Int = e(x)\nend\n', ['TraitWorld', 'RPl', 'RAppB', 'RAdd'])
# the same reads in an entry at a type variable, where the engine reads them at a stand-in
W = "::Int where {T<:Base.Equatable}"
pk('RAppT', f'export e\nlater(x) = 1\nfunction e(x::T){W}\n    applicable(later, x) ? 1 : "s"\nend')
pk('RHasT', f'export e\nlater(x) = 1\nfunction e(x::T){W}\n    hasmethod(later, Tuple{{T}}) ? 1 : "s"\nend')
pk('RInvT', f'export e\nh(x) = 1\nh(x::String) = 2\nfunction e(x::T){W}\n    x == x ? invoke(h, Tuple{{Any}}, x) : 1\nend')
pk('RPropT', f'export e\nfunction e(x::T){W}\n    x == x ? 1 : RDep.TAG\nend', ['RDep'])
# --- this stage's (ne8b)
# a cycle in the entry's own code, one of whose frames reads another module's constant; a second entry that reaches the
# cycle's frames only as the first one's pass left them
pk('RCyc', 'export e, e2\nf(n::Int) = n < 1 ? 1 : g(n - 1)\ng(n::Int) = n < 1 ? RDep.TAG : f(n - 1)\ne(x::Int)::Int = x > 9 ? f(x) : 1\ne2(x::Int)::Int = x > 9 ? f(x) : 1', ['RDep'])
# the same behind a third frame, an entry each (the second reads the first's frames from the cache)
pk('RCac', 'export e, e2\nh(x) = RDep.TAG\ne(x::Int)::Int = x > 9 ? h(x) : 1\ne2(x::Int)::Int = x > 9 ? h(x) : 1', ['RDep'])
# read only where a constant is known: a frame inferred at a constant
pk('RCp', 'export e, e2\nBase.@constprop :aggressive p(x, s::Symbol) = getglobal(RDep, s)\ne(x::Int)::Int = x > 9 ? p(x, :TAG) : 1\ne2(x::Int)::Int = x > 9 ? p(x, :TAG) : 1', ['RDep'])
# a recursion inference limits
pk('RLim', 'export e\nstruct Wp{T}; x::T; end\nr(x, n::Int) = n < 1 ? RDep.TAG : r(Wp(x), n - 1)\ne(x::Int)::Int = x > 9 ? r(x, x)::Int : 1', ['RDep'])
# a plain package's cycle, its raises, its exception types, its effects; Q2: the same with its code in its image
QL = """export C5, C6, Q1, Q2, Q3, Q4, Q5, Q6
struct Q1; x::Int; end; struct Q2; x::Int; end; struct Q3; x::Int; end; struct Q4; x::Int; end; struct Q5; x::Int; end; struct Q6; x::Int; end
module Sub; const PT = 1; end
cf(n::Int) = n < 1 ? 1 : cg(n - 1)
cg(n::Int) = n < 1 ? getglobal(Sub, :PT) : cf(n - 1)
Base.length(h::Q1) = cf(h.x)
mk(h) = 1
Base.length(h::Q2) = (mk(h); throw(ErrorException("no length")))
Base.length(h::Q3) = (mk(h); throw(ErrorException(string("no length: ", h.x))))
lo(h) = h.x
Base.length(h::Q4) = lo(h)
Base.length(h::Q5) = 1
const TBL = Ref{Any}(1)
Base.@assume_effects :foldable Base.length(h::Q6) = getfield(TBL, :x)
const C5 = Q5(3); const C6 = Q6(3)"""
pk('RQl', QL, checked=False)
pk('RQp', QL + '\nfor H in (Q1, Q2, Q3, Q4, Q5, Q6); precompile(length, (H,)); end', checked=False)
for (n, q) in (('Q', 'RQl'), ('P', 'RQp')):
    pk(f'R{n}cyc', 'export e\ne(h::Q1)::Int = h.x > 9 ? length(h) : 1', [q])
    pk(f'R{n}raise', 'export e\ne(h::Q2)::Int = h.x > 9 ? length(h) : 1', [q])
    pk(f'R{n}raisew', 'export e\ne(h::Q3)::Int = h.x > 9 ? length(h) : 1', [q])
    pk(f'R{n}exct', 'export e\ne(h::Q4)::Int = h.x > 9 ? length(h) : 1', [q])
    pk(f'R{n}fold', 'export e\ne(h::Q5)::Int = h.x > 9 ? (length(C5) === 1 ? 1 : "s") : 1', [q])
    pk(f'R{n}asm', 'export e\ne(h::Q6)::Int = h.x > 9 ? length(C6) : 1', [q])
# the same of a checked package's and of its own
pk('RExc', 'export e\nown(x) = x\ne(x::Int)::Int = x > 9 ? (try own(x) catch; "s" end) : 1')
pk('RFol', 'export e\nown(x) = 1\ne(x::Int)::Int = x > 9 ? (own(3) === 1 ? 1 : "s") : 1')
# constants whose value is mutable, or inside another
pk('RMut', """export e, e2
mutable struct Mt; const a::Any; b::Any; end
const M1 = Mt(1, 1)
const NT = (; a = 1, b = Ref{Any}(1))
e(x::Int)::Int = x > 9 ? M1.a : 1
e2(x::Int)::Int = x > 9 ? NT.a : 1""")
# an asserted effect in a checked package's method
pk('RAsm', 'export look, lookn, looks, TBL\nconst TBL = Ref{Any}(1)\nBase.@assume_effects :foldable look(x::Int)::Int = getfield(TBL, :x)::Int\nBase.@assume_effects :foldable lookn(x::Int)::Int = TBL[]::Int\nlooks(x::Int)::Int = (Base.@assume_effects :foldable getfield(TBL, :x))::Int')
# asserted over a call of no known effects: refused, in a session and where an image is written alike
pk('RAsn', 'export e\ne(x::Int)::Int = x > 9 ? lookn(3) : 1', ['RAsm'])
pk('RAss', 'export e\ne(x::Int)::Int = x > 9 ? looks(3) : 1', ['RAsm'])
pk('RAsu', 'export e\ne(x::Int)::Int = x > 9 ? look(3) : 1', ['RAsm'])
# memberships the engine's own rules ask for: a declared result under a set, an assertion, a test at a type variable
pk('RMr', 'export e\ne(x::HT)::Base.Equatable = x', ['RPl', 'RAdd'])
pk('RMi', 'export e\ne(x::HT)::Int = x.x > 9 ? (x isa Base.Equatable ? 1 : "s") : 1', ['RPl', 'RAdd'])
pk('RTy', 'export e, Wr\nstruct Wr{T}; x::T; end\nfunction e(x::Wr{T})::Int where {T <: Base.Equatable}\n    return x isa Base.Equatable ? "s" : 1\nend')
# an operation's method with an argument of no type, read at the member's: its signature rests on the membership
pk('RSrv', 'export e, Col, T3\n@trait Col{T} begin\n    cput(s::Col, n::T)::Int\nend\nstruct T3{T}; x::T; end\ncput(a::T3{Int}, n)::Int = a.x + n\n@implement Col{T} T3{T} where {T}\ne(x::Int)::Int = x')
# a contract's and a declaration's call at an open value, whose signature another argument's membership satisfies
pk('ROpD', 'export Shp, Sq, sop, dq\n@trait Shp begin\n    sop(s::Shp, b::Base.Equatable)::Int\nend\nstruct Sq; x::Int; end\nsop(a::Sq, b::Base.Equatable)::Int = a.x\n@implement Shp Sq\n@declare dq(s::Shp, b::Base.Equatable)::Int\ndq(s, b)::Int = 1')
pk('ROpU', 'export e\nfunction e(x::T, h::HT)::Int where {T <: Shp}\n    return sop(x, h)\nend', ['ROpD', 'RPl', 'RAdd'])
pk('ROpV', 'export e\nfunction e(x::T, h::HT)::Int where {T <: Shp}\n    return dq(x, h)\nend', ['ROpD', 'RPl', 'RAdd'])
pk('ROpW', 'export e\nfunction e(x::Sq, h::HT)::Int\n    return dq(x, h)\nend', ['ROpD', 'RPl', 'RAdd'])
# an `invoke` at a signature of more methods than any lookup's limit
pk('RInvB', 'export e\ne(x::Int)::Int = x > 9 ? (invoke(==, Tuple{Any,Any}, x, 2) ? 1 : 2) : 1')
# an obligation on a method its owner's check reads through one entry
pk('RDis', 'export e\ne(x::Int)::Int = x > 9 ? RDep.low(x) : 1', ['RDep'])
# a union's split, a finalizer, a closure
pk('RUs', 'export e\nh(x) = 1\ne(x::Union{Int,Float64})::Int = x > 9 ? h(x) : 1')
pk('RFi', 'export e\nfy(x) = 1\nfz(r) = fy(r)\ne(x::Int)::Int = (Core.finalizer(fz, Ref(x)); 1)')
pk('RClo', 'export e\nh(x) = 1\nap(f, x) = f(x)\ne(x::Int)::Int = x > 9 ? ap(y -> h(y), x) : 1')
from stands import stands
stands(P, 'RPl', 'RPp', 'RQl', 'RQp')
for n, (src, deps) in P.items():
    os.makedirs(f'{D}/{n}/src', exist_ok=True)
    open(f'{D}/{n}/Project.toml', 'w').write(f'name = "{n}"\nuuid = "{uid(n)}"\nversion = "0.1.0"\n' + ('\n[deps]\n' + ''.join(f'{d} = "{uid(d)}"\n' for d in deps) if deps else ''))
    open(f'{D}/{n}/src/{n}.jl', 'w').write(src)
print(' '.join(P))
