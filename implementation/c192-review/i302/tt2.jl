# Open issue 302: how far a build's queue follows a recursion whose tuple grows in length, by a bound K on the length
# (the recursion stops where the tuple reaches K). For each K: `typeinf_ext_toplevel` (the entry every native output
# takes: a package image, a system image, a trimmed build) of the recursion at a tuple of one, its time, the method's
# instances afterwards, the longest tuple among them, their signature depths. Vanilla Julia: inference limits the
# recursion and the queue follows no instance an invoke names, so the count does not grow with K. Where the count
# grows as K, the queue follows every length; JuliaLang/julia#57873's recursion (Compiler/test/inference.jl:6620),
# which has no K, then never ends.
#     julia --startup-file=no tt2.jl [K…]   (default 4 8 16 32)
const CC = Base.Compiler
println("# tt2: julia ", Base.GIT_VERSION_INFO.commit_short,
        isdefined(CC, :MAX_NAMED_INSTANCES) ? ", MAX_NAMED_INSTANCES $(CC.MAX_NAMED_INSTANCES)" : "")
flush(stdout)
depth(t) = isdefined(CC, :signature_depth) ? CC.signature_depth(t) : -1
Ks = isempty(ARGS) ? [4, 8, 16, 32] : parse.(Int, ARGS)
for K in Ks
    f = Symbol(:ttk, K)
    @eval function $f(a::Vector{String}, pref::NTuple{N,String}) where {N}
        ret = String[]
        N >= $K && return ret
        for j in a
            append!(ret, $f(a[2:end], (pref..., "")))
        end
        return ret
    end
    fn = getglobal(Main, f)
    m = only(methods(fn))
    t0 = time()
    code = CC.typeinf_ext_toplevel(Any[Core.svec(Any, Tuple{typeof(fn), Vector{String}, Tuple{String}})],
                                   [Base.get_world_counter()], CC.TRIM_NO, false)
    t = time() - t0
    sp = Core.MethodInstance[mi for mi in Base.specializations(m) if mi isa Core.MethodInstance]
    lens = Int[length(mi.specTypes.parameters[3].parameters) for mi in sp
               if mi.specTypes.parameters[3] isa DataType && !Base.isvarargtype(mi.specTypes.parameters[3])]
    println("K=", K, ": ", round(t, digits = 2), " s, ", length(code), " entries, ", length(sp), " instances, longest tuple ",
            maximum(lens; init = 0), ", signature depths ", sort!(unique(Int[depth(mi.specTypes) for mi in sp])),
            ", rss ", Sys.maxrss() ÷ 2^20, " MB")
    flush(stdout)
end
println("tt2: done")
