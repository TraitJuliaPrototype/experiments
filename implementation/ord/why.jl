# why.jl <case>: the whole message, then for each instance of the call tree of `linefit` its cached result and effects (finding 661)
using Uncertain, Numerics
const CC = Core.Compiler; const C = ARGS[1]
const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}
f(xs, ms) = linefit(xs, ms)
ms = M[M(1.0, 0.1), M(3.0, 0.2), M(2.0, 0.1)]; xs = [0.0, 1.0, 2.0]
C == "types" && Base.return_types(f, Tuple{X,V})
C == "linefit" && linefit(xs, ms)
r = try Base.invokelatest(f, xs, ms); "right" catch e; "RAISES " * sprint(showerror, e) end
println("CASE\t", C, "\t", r)
seen = IdSet{Any}()
function walk(ci, d)
    ci isa Core.CodeInstance || return
    mi = CC.get_ci_mi(ci); (mi in seen || d > 14) && return; push!(seen, mi)
    eff = CC.decode_effects(ci.ipo_purity_bits)
    s = string(mi.specTypes); occursin("Measurement", s) || return
    println("  "^d, first(s, 170), "  ->  ", ci.rettype, "  nort=", eff.nortsite, " nodyn=", eff.nodyncall, " worlds=", ci.min_world, ":", ci.max_world == typemax(UInt) ? "inf" : ci.max_world, " owner=", ci.owner)
    for e in ci.edges; walk(e, d + 1); end
end
for m in Base.method_instances(f, (X, V), Base.get_world_counter()); isdefined(m, :cache) && walk(m.cache, 0); end
