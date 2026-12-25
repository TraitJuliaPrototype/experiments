# 871c.jl: the way from each caller that holds to the code that ended under it (the builder's case, the search for callers taken out)
include(joinpath(ENV["K"], "cases.jl")); ENV["PATCH"] == "1" && include(joinpath(ENV["PH"], "fix951.jl")); Base.invokelatest(break_rule!, "callers")
Base.invokelatest() do
    verdict(handed, (Int,)); w = Base.get_world_counter()
    say(ci) = string(ci.def, " worlds ", ci.min_world, "..", ci.max_world == typemax(UInt) ? "" : ci.max_world, ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(ci), ci) != 0 ? " cached" : " uncached", " id ", objectid(ci) % 10000)
    backs(ci) = (mi = CC.get_ci_mi(ci); isdefined(mi, :backedges) ? [x isa Core.CodeInstance ? string(objectid(x) % 10000) : "sig" for x in mi.backedges] : [])
    function walk(ci, depth, seen)
        ci in seen && return; push!(seen, ci)
        println("  "^depth, say(ci), "   backedges of its instance ", backs(ci))
        for e in ci.edges
            e isa Core.CodeInstance && e.owner === ci.owner || (e isa Core.MethodInstance && depth < 3 && println("  "^(depth+1), "[instance] ", e); continue)
            if e.max_world != typemax(UInt); println("  "^(depth+1), "ENDED ", say(e), "   backedges of its instance ", backs(e))
            elseif ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(e), e) == 0; walk(e, depth + 1, seen); end
        end
    end
    each_code(ci -> ci.owner isa CC.ClosedCheck && ci.max_world == typemax(UInt) && CC.get_ci_mi(ci).def.name in (:handed, :at_ints) && walk(ci, 0, Base.IdSet{Any}()))
end; flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
