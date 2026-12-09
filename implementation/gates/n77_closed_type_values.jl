# Gate (compiler §7.6, §4.10): in a closed build a type value's membership (`@implement CellKind Type{Int64}`) lists
# the type value as a member, as an entry at a concrete type lists that type: a call at a value known only by a
# trait over type values branches over them, and a store at the type value compiles. Fails on `next` 125ce672a5
# (the closed check counts no member of `CellKind`, so the split has no branch and the call stays unresolved).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n77_closed_type_values.jl
using TraitWorld, Test
const CC = Base.Compiler

module K
using TraitWorld
@trait_module bounded = false
export CellKind, kindname
@trait CellKind begin
    kindname(k::CellKind)::Symbol
end
for T in (Int64, Float64, String)
    @eval @implement CellKind Type{$T} begin
        kindname(k) = $(QuoteNode(Symbol(T)))
    end
end
alloc(::Type{T}, n::Int) where {T} = Vector{T}(undef, n)
function run(ks::Vector{CellKind})
    s = 0
    for i in eachindex(ks)
        k = ks[i]                               # (by index: iteration's tuple holds a type value by its kind)
        s += length(String(kindname(k)))        # an operation at a type value known only by its trait
        s += length(alloc(k, 2))                # a plain method chosen by the type value
    end
    return s
end
end

@test K.run(K.CellKind[Int64, Float64, String]) == 5 + 7 + 6 + 6
# the members a closed build lists for the set: its type values, from their entries
ms = CC.closed_candidates_in(K.CellKind, Base.IdSet{Any}(), Any[], 0)
println("members of CellKind: ", ms)
@test ms !== nothing && Type{Int64} in ms && Type{Float64} in ms && Type{String} in ms
# the closed check of a program that calls an operation and a plain method at a type value known only by its trait
mi = Base.method_instance(K.run, (Vector{K.CellKind},))
errors, parents, members, rounds = Base.invokelatest(CC.closed_check, Any[mi], Base.get_world_counter())
isempty(errors) || foreach(e -> (x = e[2]; println("ERROR ", x isa CC.TrimVerifier.CallMissing ? (x.desc, x.codeinfo.code[x.stmtidx]) : x)), errors)
@test isempty(errors)
println("n77_closed_type_values: OK")
