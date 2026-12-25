# reach.jl <file defining main> <method name>...: the calls by which the closed check's code of `main` reaches each method, the shortest way
using TraitWorld
const TW = TraitWorld; const CC = Base.Compiler
include(ARGS[1])
let world = Base.get_world_counter(), sig = Tuple{typeof(main),Vector{String}}
    TW._build_base(); world = Base.get_world_counter()
    got = TW._build_sites(sig, world, TW._record_sites(sig, world); beside = Any[TW._START])
    codes = Dict{Any,Any}(); for ci in got[7]; get!(codes, CC.get_ci_mi(ci), ci); end
    println(length(codes), " instances")
    from = IdDict{Any,Any}(); work = Any[mi for mi in keys(codes) if mi.def isa Method && (mi.def.name === :main || mi.specTypes === TW._START)]
    foreach(mi -> from[mi] = nothing, work)
    while !isempty(work)
        mi = popfirst!(work); ci = get(codes, mi, nothing)
        (ci === nothing || !isdefined(ci, :edges)) && continue
        for (_, e) in CC.ForwardToBackedgeIterator(ci.edges)
            e isa Core.MethodInstance && haskey(codes, e) && !haskey(from, e) && (from[e] = mi; push!(work, e))
        end
    end
    for name in ARGS[2:end]
        hits = [mi for mi in keys(codes) if mi.def isa Method && string(mi.def.name) == name]
        println("== $name: ", length(hits), " instances")
        for mi in first(hits, 2)
            haskey(from, mi) || (println("  (no call reaches it: an entry of its own) ", first(string(mi), 160)); continue)
            while mi !== nothing; println("  ", first(string(mi), 200)); mi = from[mi]; end
            println()
        end
    end
end
