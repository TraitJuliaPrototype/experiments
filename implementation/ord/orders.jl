# orders.jl <case>: what is inferred before the caller, and how the caller is inferred (finding 661)
using Uncertain, Numerics
const CC = Core.Compiler; const C = ARGS[1]
const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}
f(xs, ms) = linefit(xs, ms)
g(xs, ms) = Numerics.fitted(ms, ms)
w() = Base.get_world_counter()
mi(f, a...) = Base.specialize_method(Base._which(Tuple{Core.Typeof(f), a...}; world = w()))
ci(f, a...) = (m = mi(f, a...); isdefined(m, :cache) ? m.cache : nothing)
function show_ci(name, c)
    c === nothing && return println("   ", name, ": no code")
    e = CC.decode_effects(c.ipo_purity_bits)
    println("   ", name, ": ", c.rettype, " nortsite ", e.nortsite, " nodyncall ", e.nodyncall)
end
sub(T) = ccall(:jl_subtype, Cint, (Any, Any), T, Numerics.FloatLike)
ops = split(C, '+')
for o in ops
    o == "types" && println(Base.return_types(f, Tuple{X,V}))
    o == "pre" && precompile(f, (X, V))
    o == "member" && println("member ", M <: Numerics.FloatLike)
    o == "typeinf_type" && println(CC.typeinf_type(CC.NativeInterpreter(w()), mi(f, X, V)))
    o == "typeinf_ext" && println(CC.typeinf_ext_toplevel(CC.NativeInterpreter(w()), mi(f, X, V), CC.SOURCE_MODE_ABI).rettype)
    o == "typeinf_none" && println(CC.typeinf_ext(CC.NativeInterpreter(w()), mi(f, X, V), CC.SOURCE_MODE_NOT_REQUIRED).rettype)
    o == "which" && println(Base._which(Tuple{typeof(Numerics.fitted), V, V}; world = w()).method.name)
    o == "whichl" && println(Base._which(Tuple{typeof(linefit), X, V}; world = w()).method.name)
    o == "preg" && precompile(g, (X, V))
    o == "prefit" && precompile(Numerics.fitted, (V, V))
    o == "prelin" && precompile(linefit, (X, V))
    o == "abs2" && println(Base.return_types(abs2, Tuple{M}))
    o == "pow" && println(Base.return_types(^, Tuple{M,Int}))
    o == "preabs2" && precompile(abs2, (M,))
    o == "infer_abs2_caller" && precompile(x -> abs2(x), (M,))
    # the compiler called as the runtime calls it, at a policy: in the world its own code is fixed at, or in the latest
    o == "fixed-plain" && Base.invoke_in_world(ccall(:jl_get_typeinf_world, UInt, ()), CC.typeinf_ext_toplevel, mi(f, X, V), w(), CC.SOURCE_MODE_ABI, CC.TRIM_NO, false)
    o == "fixed-facts" && Base.invoke_in_world(ccall(:jl_get_typeinf_world, UInt, ()), CC.typeinf_ext_toplevel, mi(f, X, V), w(), CC.SOURCE_MODE_ABI, CC.TRIM_NO, true)
    o == "latest-plain" && CC.typeinf_ext_toplevel(mi(f, X, V), w(), CC.SOURCE_MODE_ABI, CC.TRIM_NO, false)
    o == "latest-facts" && CC.typeinf_ext_toplevel(mi(f, X, V), w(), CC.SOURCE_MODE_ABI, CC.TRIM_NO, true)
    o == "policy" && println("policy of f by facts: ", CC.mi_policy_facts(mi(f, X, V)), ", NativeInterpreter's default: ", CC.NativeInterpreter(w()).facts)
end
println("CASE ", C)
show_ci("f", ci(f, X, V)); show_ci("linefit", ci(linefit, X, V)); show_ci("fitted", ci(Numerics.fitted, V, V))
c = ci(linefit, X, V)
if c !== nothing
    println("   edges of linefit that are no code:")
    for e in c.edges; e isa Core.CodeInstance || println("      ", first(string(e), 200)); end
end
for (h, a) in ((abs2, (M,)), (^, (M, Int)), (*, (M, M)), (Numerics.average, (V,)), (Numerics.mean, (typeof(identity), V))); show_ci(string(h, a), ci(h, a...)); end
