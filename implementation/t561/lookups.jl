# t561 (finding 580): the absence edges in the code that loading a package brings: how many, on how many signatures (one object per pair and image), on how many
# pairs, and what asking them costs.      lookups.jl <Package> [list]
isabs(s) = (u = Base.unwrap_unionall(s); u isa DataType && u.name === Tuple.name && length(u.parameters) == 3 && u.parameters[1] === typeof(Core.implements))
instances(f) = Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m); isdefined(mi, :cache) || continue; c = mi.cache
        while true; f(c); isdefined(c, :next) || break; c = c.next; end
    end
end
const HAD = IdSet{Any}(); instances(c -> push!(HAD, c)); p = Symbol(ARGS[1]); @eval using $p
const SIGS = IdDict{Any,Int}(); global n = 0; global withedge = 0
instances() do c
    c in HAD && return; global n += 1; had = false
    for i in 2:length(c.edges); c.edges[i-1] === 0 && isabs(c.edges[i]) || continue; SIGS[c.edges[i]] = get(SIGS, c.edges[i], 0) + 1; had = true; end
    had && (global withedge += 1)
end
W = Base.get_world_counter(); ask(s) = Base._methods_by_ftype(s, nothing, -1, W, false, Ref{UInt}(0), Ref{UInt}(typemax(UInt)), Ref{Int32}(0))
cost(s) = (ask(s); minimum(@elapsed(ask(s)) for _ in 1:3))
pairs_ = Dict{Any,Vector{Int}}(); for (s, k) in SIGS; push!(get!(() -> Int[], pairs_, s), k); end
c = [(cost(s), k) for (s, k) in SIGS]; ms(x) = string(round(1e3 * x; digits = 1), " ms")
println(rpad(p, 28), n, " instances, ", withedge, " with an absence edge; edges ", sum(values(SIGS); init = 0), " on ", length(SIGS), " signatures of ", length(pairs_), " pairs; ", length(methods(Core.implements)),
    " methods of implements; one lookup ", round(Int, 1e6 * sum(first, c; init = 0.0) / max(1, length(c))), " us; every edge asked ", ms(sum(x -> x[1] * x[2], c; init = 0.0)), ", every signature ", ms(sum(first, c; init = 0.0)),
    ", every pair ", ms(sum(cost, keys(pairs_); init = 0.0)))
length(ARGS) > 1 && for (s, k) in sort!(collect(pairs_); by = x -> -sum(x[2])); println("    ", k, "  ", round(Int, 1e6 * cost(s)), " us  ", first(string(s), 180)); end
