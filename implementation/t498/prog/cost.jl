# The cost of loading the library and of defining methods that name no trait (E-862). One line a run:
# load, the first 20 definitions, then the median of 20 blocks of 100 definitions, per definition; with and without chains
t0 = time_ns(); using TraitWorld; load = (time_ns() - t0) / 1e6
block(k, chain, n) = Meta.parse("module B$k$(chain)\n" * join((chain == "c" ? "f$i(x::S, y::R) where {X<:Real,S<:X,R<:X} = $i" : "f$i(x::S, y::R) where {S<:Real,R<:Real} = $i" for i in 1:n), "\n") * "\nend")
# (4cdd2d5 raises on each chained one: caught, statement by statement)
run1(ex) = (t = time_ns(); for s in ex.args[3].args; s isa LineNumberNode || try Core.eval(Main, s) catch; end; end; (time_ns() - t) / 1e3)
res = Dict{String,Tuple{Float64,Float64}}()
for c in ("p", "c")
    first20 = run1(block(0, c, 20)) / 20
    v = sort!([run1(block(k, c, 100)) / 100 for k in 1:20]); res[c] = (first20, v[10])
end
println("load $(round(load; digits=0)) ms | plain: first 20 $(round(res["p"][1]; digits=0)) us each, then $(round(res["p"][2]; digits=1)) us | chained: first 20 $(round(res["c"][1]; digits=0)) us each, then $(round(res["c"][2]; digits=1)) us")
