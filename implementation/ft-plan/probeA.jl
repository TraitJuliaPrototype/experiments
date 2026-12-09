# Probe A: Base's container and printing functions at an opaque stand-in (rule 7, rule 14, rule 22's list).
include(joinpath(@__DIR__, "common.jl"))
module OP
struct O1 end          # an opaque stand-in: a concrete type with no method but those at Any
struct O2 end
loop(v) = (n = 0; for x in v; n += 1; end; n)
firstof(v) = v[1]
store!(v, x) = (v[1] = x; v)
swap!(v) = (a = v[1]; v[1] = v[2]; v[2] = a; v)
pair(x, y) = (x, y)
comp(v) = [x for x in v]
zipl(v, w) = (n = 0; for (a, b) in zip(v, w); n += 1; end; n)
enum(v) = (n = 0; for (i, a) in enumerate(v); n += i; end; n)
refget(x) = Ref(x)[]
dset!(d, k, x) = (d[k] = x; d)
dget(d, k) = d[k]
dgetn(d, k) = get(d, k, nothing)
isnum(x) = x isa Number ? 1 : 2
keep(v) = filter(x -> true, v)
nt(x) = (a = x, b = 1)
emptyv(x::T) where {T} = T[]
fillv(x) = fill(x, 3)
unionidiom(x::Int) = (i = findfirst(==(x), [1, 2, 3]); i + 1)     # a control: Julia's idiom on a Union{Nothing, Int}
strerr(x) = x + "a"                                               # a control: no method at concrete types
end
using .OP: O1, O2
VO = Vector{O1}
for (n, f, a) in Any[
    ("push!(::Vector{O}, ::O)", push!, (VO, O1)), ("pop!", pop!, (VO,)), ("getindex(v, i)", OP.firstof, (VO,)),
    ("setindex!", OP.store!, (VO, O1)), ("swap two elements", OP.swap!, (VO,)), ("length", length, (VO,)),
    ("isempty", isempty, (VO,)), ("first", first, (VO,)), ("last", last, (VO,)), ("eltype", eltype, (VO,)),
    ("similar", similar, (VO,)), ("copy", copy, (VO,)), ("reverse", reverse, (VO,)), ("vcat", vcat, (VO, VO)),
    ("append!", append!, (VO, VO)), ("collect", collect, (VO,)), ("map(identity, v)", map, (typeof(identity), VO)),
    ("for x in v", OP.loop, (VO,)), ("comprehension", OP.comp, (VO,)), ("zip loop", OP.zipl, (VO, VO)),
    ("enumerate loop", OP.enum, (VO,)), ("filter with a closure", OP.keep, (VO,)), ("T[]", OP.emptyv, (O1,)),
    ("fill(x, 3)", OP.fillv, (O1,)), ("tuple (x, y)", OP.pair, (O1, O2)), ("named tuple", OP.nt, (O1,)),
    ("Ref(x)[]", OP.refget, (O1,)), ("Some(x)", Some, (O1,)), ("Pair(x, 1)", Pair, (O1, Int)),
    ("x isa Number (folds)", OP.isnum, (O1,)),
    ("==(x, y)", ==, (O1, O1)), ("isequal", isequal, (O1, O1)), ("hash(x, h)", hash, (O1, UInt)),
    ("in(x, v)", in, (O1, VO)), ("unique", unique, (VO,)),
    ("Dict{O, Int} setindex!", OP.dset!, (Dict{O1, Int}, O1, Int)), ("Dict{O, Int} getindex", OP.dget, (Dict{O1, Int}, O1)),
    ("Dict{O, Int} get(d, k, nothing)", OP.dgetn, (Dict{O1, Int}, O1)), ("Dict{Int, O} setindex!", OP.dset!, (Dict{Int, O1}, Int, O1)),
    ("push!(::Set{O}, ::O)", push!, (Set{O1}, O1)),
    ("string(x)", string, (O1,)), ("repr(x)", repr, (O1,)), ("show(::IOBuffer, x)", show, (IOBuffer, O1)),
    ("print(::IOBuffer, x)", print, (IOBuffer, O1)), ("show(::IOBuffer, v)", show, (IOBuffer, VO)),
    ("sort!(v): isless has no method", sort!, (VO,)), ("sum(v): + has no method", sum, (VO,)),
    ("length(x): no method", length, (O1,)), ("iterate(x): no method", OP.loop, (O1,)),
    ("control: findfirst(...) + 1", OP.unionidiom, (Int,)), ("control: Int + String", OP.strerr, (Int,)),
  ]
    rep(n, f, a)
end
# the design note's example (rule 7): map over a declared callable, both variables open
module MP
using TraitWorld
@trait_module
export mymap
function mymap(f::Callable{Tuple{T}, S}, v::Vector{T}) where {T, S}
    out = Vector{S}(undef, length(v))
    for i in 1:length(v)
        out[i] = f(v[i])
    end
    return out
end
end
println("box_signature(mymap) today: ", TraitWorld.box_signature(first(methods(MP.mymap))))
for m in methods(MP.mymap); println("   method: ", m.sig); end
rep("mymap at opaque T and S (a box of the callable)", MP.mymap, (Dynamic{Callable{Tuple{O1}, O2}}, VO))
println("done")
