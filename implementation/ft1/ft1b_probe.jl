# FT-1b probe: the three lists of rule 15 at small cases, each site with its owner, place and cause.
#     julia --project=<TraitWorld tree> ft1b_probe.jl
using TraitWorld
function show3(name, f, tt)
    r = fully_typed(f, tt)
    println("== ", name, ": fully typed ", isfullytyped(r), ", counts ", nomethod_counts(r))
    for (l, xs) in (("refused", r.nomethods), ("reported", r.nomethods_reported), ("counted", r.nomethods_elsewhere))
        for s in xs
            println("  ", l, " ", s.call, " at ", s.file, ":", s.line, " owner ", s.owner, " stakeholders ", s.stakeholders)
            foreach(c -> println("      ", c), s.cause)
        end
    end
end
pushwrong(v::Vector{Int}) = (push!(v, "a"); length(v))
pushmaybe(v::Vector{Int}, k::Int) = k > 0 ? (push!(v, "a"); 0) : length(v)
pushany(v::Vector{Int}, x::Union{Int,String}) = (push!(v, x); length(v))
mutable struct Counter; count::Int; end
setwrong(s::Counter) = (s.count = "a"; s.count)
typedlocal(k::Int) = (x::Int = k > 0 ? "a" : 1; x)
show3("pushwrong", pushwrong, (Vector{Int},))
show3("pushmaybe", pushmaybe, (Vector{Int}, Int))
show3("pushany", pushany, (Vector{Int}, Union{Int,String}))
show3("setwrong", setwrong, (Counter,))
show3("typedlocal", typedlocal, (Int,))
exit(0)
