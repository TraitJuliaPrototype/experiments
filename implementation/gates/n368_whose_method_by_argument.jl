# n368 (stage own, part 2): a function's owner declares which arguments make a method somebody's own (traits §12.2; compiler §1.2),
# and Base declares it of its container functions. In the setting `all`:
# - a store, `x.f = v` and `v[i] = x`, whose container is known and whose value is not, is a fact: inferred, with an edge, the
#   conversion to the field's type inside it, and in the deep class but for that conversion;
# - a method for the value's type is a pirate's, which the message says, with `convert` in its place; strict mode refuses it
#   where code of the deep class calls it; the value's own `convert` is followed;
# - a tuple of one's own types is not one's own; at the container's own type a method is its owner's.
# Without the setting (plain code) no call changes.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n368_whose_method_by_argument.jl
using TraitWorld
if isempty(ARGS)
    J = Base.julia_cmd()
    for (F, w) in ((`--compile-by-facts=all`, "all"), (``, "product"))
        run(`$J --startup-file=no $F --project=$(dirname(Base.active_project())) $(@__FILE__) $w`)
    end
    println("n368: OK"); exit(0)
end
const ALL = ARGS[1] == "all"; const CC = Base.Compiler
const bad = String[]; check(ok, what) = ok || (push!(bad, what); println("FAILED ($(ARGS[1])) ", what))
module Mine; struct V end; struct C; v::Vector{Int}; end; end
module Lib; mutable struct S; n::Int; b::Bool; end; put!(s::S, v::Vector{Any}) = (s.b = v[1]; s.n); set!(a::Vector{Int}, v::Vector{Any}) = (a[1] = v[1]; a); known!(a::Vector{Int}, v::Float64) = (a[1] = v; a); end
fact(T) = CC.is_fact_sig(T)
check(fact(Tuple{typeof(setproperty!), Lib.S, Symbol, Any}) == ALL, "a field's store is a fact")
check(fact(Tuple{typeof(setindex!), Vector{Int}, Any, Any}) == ALL, "an item's store is a fact")
check(!fact(Tuple{typeof(setindex!), Vector, Any, Int}), "not where the container is not known")
check(!fact(Tuple{typeof(getindex), Vector{Int}, Any}), "an index counts at getindex")
check(fact(Tuple{typeof(getindex), Tuple{Any,Int}, Int}) == ALL && fact(Tuple{typeof(iterate), Tuple{Any,Int}, Any}) == ALL, "a tuple is Julia's")
check(!fact(Tuple{typeof(convert), Type{Int}, Any}), "convert is its value's owner's too")
run1(f, a...) = Base.invokelatest(f, a...)
s = Lib.S(1, false); run1(Lib.put!, s, Any[true]); check(s.b, "the store runs")
check(run1(Lib.set!, [1], Any[2.0]) == [2], "the item's store converts")
sites(f) = [e for m in methods(f) for mi in Base.specializations(m) if mi isa Core.MethodInstance && isdefined(mi, :cache) for e in mi.cache.edges if e isa Core.CodeInstance || e isa Core.MethodInstance]
check(any(e -> CC.get_ci_mi(e).def.name === :setproperty!, filter(e -> e isa Core.CodeInstance, sites(Lib.put!))) || !ALL, "an edge to the store")
# whose method
function last_owned(f, sig)
    m = Base.invokelatest(which, f, sig); r = (TraitWorld.owned_method(m), sprint(io -> print(io, TraitWorld._owner_only_what(m.sig), " ", TraitWorld._owner_only_fix(m.sig, Mine))))
    Base.delete_method(m); return r
end
@eval Mine Base.setindex!(a::Vector{Int}, v::V, i::Int) = a
o, why = last_owned(setindex!, (Vector{Int}, Mine.V, Int))
check(!o && occursin("only by a type at its first argument", why) && occursin("`convert`", why), "a store for a value's type: $why")
@eval Mine Base.setindex!(c::C, v, i::Int) = c
check(last_owned(setindex!, (Mine.C, Int, Int))[1], "a store in one's own container")
@eval Mine Base.length(::Tuple{V}) = 7
o, why = last_owned(length, (Tuple{Mine.V},))
check(!o && occursin("a tuple type there is Julia's", why), "a tuple of one's own: $why")
@eval Mine Base.getindex(::Vector{Int}, ::V) = 3
check(last_owned(getindex, (Vector{Int}, Mine.V))[1], "an index of one's own")
run1(Lib.known!, [1], 2.0)
TraitWorld.strict!(true)
raised(ex) = try Core.eval(Mine, ex); nothing catch x; x end
e = raised(:(Base.setindex!(a::Vector{Int}, v::Float64, i::Int) = a))
check((e isa PirateError) == ALL, "strict mode: $(typeof(e))")
e === nothing && Base.delete_method(Base.invokelatest(which, setindex!, (Vector{Int}, Float64, Int)))
e = raised(:(Base.convert(::Type{Int}, ::V) = 5))
check(e === nothing && run1(Lib.set!, [1], Any[Mine.V()]) == [5], "the value's owner writes convert: $e")
isempty(bad) || exit(1)
println("n368 ($(ARGS[1])): ok")
