# Why the check signature of the `demo` session's methods cannot be formed: the reasons of the 26 the fix lost, and how many
# give none. On the builder's depot and julia (e3ca681860), whose demonstrators are precompiled.
using TraitWorld, CairoMakie, Distributions, Interpolations, IntervalArithmetic, OffsetArrays, PlainODE, PlainPlots, PlainTables, StaticArrays, StatsBase, TraitCSV, TraitDifferentialEquations, TraitMakie, TraitTables, Unitful
const WANT = Set(["old_camera3d.jl:107","pdmat.jl:18","pdmat.jl:38","MArray.jl:75","utils.jl:92","utils.jl:91","cubic_cache_pool.jl:53","symmetric.jl:376","symmetric.jl:380","pdmat.jl:58","constant_nd_adjoint.jl:116","constant_nd_adjoint.jl:133","constant_anchor.jl:192","viewtypes.jl:82","projection_math.jl:401","pdmat.jl:8","basic_types.jl:673","pdmat.jl:39","pdmat.jl:83","SArray.jl:328","cholesky.jl:634","RatiosFixedPointNumbersExt.jl:11","basic_types.jl:127"])
let ms = Method[], n = 0, none = 0
    Base.visit(m -> (m isa Method && push!(ms, m); nothing), Core.methodtable)
    for m in ms
        c = try Base.invokelatest(TraitWorld.check_signature, m) catch; continue end
        c.sig === nothing || continue
        n += 1
        isempty(c.unhandled) && (none += 1; none <= 12 && println("NO REASON  ", basename(string(m.file)), ":", m.line, "  ", first(string(m.sig), 260)))
        string(basename(string(m.file)), ":", m.line) in WANT && println("LOST  ", basename(string(m.file)), ":", m.line, " ", m.name, "\n      ", first(join(c.unhandled, "; "), 300))
    end
    println("COUNT methods ", length(ms), ", not formed ", n, ", with no reason given ", none)
end
