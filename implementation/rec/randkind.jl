# randkind.jl <differ.tsv> : the types that differ between two arms (randcmp.py), by kind: the second's narrower, wider, or neither; per program, and by whether its key is by facts.
rows = [split(l, '\t') for l in eachline(ARGS[1])]; K = Dict{Any,Int}()
ty(s) = try Core.eval(Main, Meta.parse(s)) catch; nothing end
for (seed, key, a, b) in rows
    A, B = ty(a), ty(b); (A isa Type && B isa Type) || (println("not read: ", a, " | ", b); continue)
    k = B == A ? "same" : B <: A ? "narrower" : A <: B ? "wider" : "neither"
    f = endswith(key, "true)") ? "by facts" : "plain"
    K[(parse(Int, seed), f, k)] = get(K, (parse(Int, seed), f, k), 0) + 1
end
for (k, n) in sort!(collect(K); by = first) println("program ", k[1], ", ", k[2], ": the stage's ", k[3], ": ", n) end
for d in ("narrower", "wider", "neither") println("KIND ", d, " ", sum(n for (k, n) in K if k[3] == d; init = 0)) end
