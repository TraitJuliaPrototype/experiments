# dropped.jl: why the lookup of `PartialFn(f, p)` at a `Callable` and a `Vector{Float64}` records every membership of `Callable` (README, "The first solve").
# It repeats the rule of `ml_matches_dropped` (julia, src/gf.c) over all methods: which the lookup counts as dropped at a set, though their callee can never be this one.
const T = Base.PkgId(Base.UUID("fc9886c1-0241-47c4-acfc-eaf7404dec9a"), "TraitDifferentialEquations")
import TraitWorld
const ODE = Base.require(Base.identify_package(T, "ODECore"))
const V = Vector{Float64}
const S1 = Core.Callable{Tuple{V,V,V,Float64},Nothing}
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld." => ""), n)
cells(sig) = (a = Ref(UInt(0)); b = Ref(typemax(UInt)); c = Ref(Int32(0)); ccall(:jl_matching_methods_cells, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}), sig, nothing, -1, false, Base.get_world_counter(), a, b, c))
set(t) = ccall(:jl_has_open_set, Cint, (Any,), t) != 0
join(a, b) = ccall(:jl_could_join, Cint, (Any, Any), a, b) != 0 || ccall(:jl_could_join, Cint, (Any, Any), b, a) != 0
function dropped(q, m)
    qp = q.parameters; s = Base.unwrap_unionall(m.sig); s isa DataType || return nothing; mp = s.parameters
    va = !isempty(mp) && Base.isvarargtype(mp[end])
    (va ? length(mp) - 1 <= length(qp) : length(mp) == length(qp)) || return nothing
    at(i) = Base.rewrap_unionall(i <= length(mp) - va ? mp[i] : Base.unwrapva(mp[end]), m.sig)
    empty(i) = typeintersect(qp[i], at(i)) === Union{}
    any(i -> !set(qp[i]) && !set(at(i)) && empty(i), eachindex(qp)) && return nothing
    i = findfirst(i -> set(qp[i]) && empty(i), eachindex(qp))
    return i === nothing ? nothing : (i, at(i), empty(1), join(qp[1], at(1)), at(1))
end
g(f, p) = 1
for q in (Tuple{Type{ODE.PartialFn}, S1, V}, Tuple{typeof(g), S1, V})
    r = cells(q)
    println("CALL ", one(q, 200), "\n  methods that match ", length(r isa Core.SimpleVector ? r[1] : r), "; recorded: ", r isa Core.SimpleVector ? [one(c, 200) for c in r[2]] : "nothing")
    Base.visit(Core.methodtable) do m
        m isa Method || return
        d = dropped(q, m); d === nothing && return
        println("  counted as dropped: ", one(m.sig, 260), " at ", m.module, " ", basename(string(m.file)), ":", m.line, "\n      its callee and this one have a type in common: ", !d[3], "; could by a membership: ", d[4], "\n      argument ", d[1] - 1, " taken for the pair's member: ", one(d[2], 160), ", names a set (then: every type): ", set(d[2]))
    end
end
