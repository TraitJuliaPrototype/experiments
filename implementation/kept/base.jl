# base.jl: the build's Base as the library reads it: how many definitions, what is left out, what is in the table
using TraitWorld; const TW = TraitWorld
t = time_ns(); r = TW.build_base_report(); println("read in ", round((time_ns() - t) / 1e6; digits = 1), " ms")
println(length(r.files), " files, ", length(r.replaced), " replaced, ", length(r.left_out), " left out"); foreach(println, r.left_out)
ms = Method[]; Base.visit(m -> push!(ms, m), TW._BUILD_BASE)
println(length(ms), " methods in the table"); 
for (k, n) in sort!(collect(pairs(foldl((d, m) -> (d[m.module] = get(d, m.module, 0) + 1; d), ms; init = Dict{Module,Int}()))); by = string); println("  ", k, "  ", n); end
get(ENV, "LIST", "") == "" || foreach(s -> println("  ", s), sort!([string(m.sig, " ", m.line) for m in ms]))
