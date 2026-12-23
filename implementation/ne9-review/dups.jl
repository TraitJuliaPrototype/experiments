# point 9: ODECore's "not yet" faults counted as the engine counts them (`unique`, which tells `Array{F{_S1,_S2}} where {_S1,_S2}` from the same type with
# its variables bound in the other order) and as faults that say the same (`==` of their parts, line and kind). RUNNER of ../ne8/cores.sh.
using TraitWorld
@eval using ODECore
r = Base.invokelatest(check_bounds, ODECore)
same(a, b) = a.kind === b.kind && a.line == b.line && a.file === b.file && a.what == b.what
n = m = 0
for v in r.verdicts
    fs = [f for f in v.faults if f.kind === :notyet]
    d = eltype(fs)[]; for f in fs; any(g -> same(f, g), d) || push!(d, f); end
    global n += length(fs); global m += length(d)
    length(fs) == length(d) || println(v.method.name, ": ", length(fs), " counted, ", length(d), " that differ")
end
println("ODECore, not yet: ", n, " counted, ", m, " that differ")
# the same with the numbers of stand-ins and variables taken out of the text: which faults only a number, or an order, tells apart
norm(f) = (s = string(f.what); s = replace(s, r"where \{([^{}]*)\}" => t -> string("where {", join(sort(split(t[8:end-1], ", ")), ", "), "}")); string(f.line, " ", replace(s, r"[0-9]+" => "#")))
k = 0
for v in r.verdicts
    G = Dict{String,Vector{Any}}(); for f in v.faults; f.kind === :notyet && push!(get!(() -> Any[], G, norm(f)), f); end
    global k += length(G)
    for (s, fs) in G; length(fs) > 1 && println(v.method.name, " x", length(fs), "  ", join(unique(string(f.what) for f in fs), "\n      ") |> s -> first(s, 700)); end
end
println("ODECore, not yet: ", k, " by their text without numbers")
haskey(ENV, "DUMP") && open(ENV["DUMP"], "w") do io
    for v in r.verdicts, f in v.faults; f.kind === :notyet && println(io, v.method.name, ":", v.method.line, " ", norm(f)); end
end
