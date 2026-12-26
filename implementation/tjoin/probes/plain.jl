# The joins and `==` on every pair of plain types, to be compared between builds.   ARGS[1]: the file written
# The types: those that Base and Core export or make public, their bodies with free variables, and each inside `Vector`, `Tuple` and a union.
ts = Any[]; for m in (Core, Base), n in names(m); isdefined(m, n) || continue; t = getglobal(m, n); t isa Type || continue
    (t === Core.Any || !any(s -> s === t, ts)) && !any(s -> s === t, ts) && push!(ts, t); end
sort!(ts; by = t -> string(t)); v1132 = Set(readlines(ARGS[2])); filter!(t -> string(t) in v1132, ts)     # (the types both builds have)
bodies = Any[t.body for t in ts if t isa UnionAll]; some = ts[1:7:end]
all = vcat(ts, Any[Vector{t} for t in some], Any[Tuple{t, Int} for t in some], Any[Tuple{Vararg{t}} for t in some], Any[Union{t, Nothing} for t in some], Any[Pair{<:t, Int} for t in some])
s(f, x...) = try; string(f(x...)); catch e; "throws " * string(typeof(e)); end
n = 0; open(ARGS[1], "w") do io
    for a in all; j = [s(typejoin, a, b) for b in all]; for (b, x) in zip(all, j); println(io, a, "\t", b, "\t", x, "\t", a == b); end; global n += length(all); end
    for a in bodies, b in vcat(bodies[1:9:end], ts[1:9:end]); println(io, a, "\t", b, "\t", s(typejoin, a, b), "\t", s(typejoin, b, a)); global n += 1; end
end; println(length(all), " types, ", length(bodies), " bodies, ", n, " pairs")
