# FT-A1 review, probe Q4 (question 1, the cost of "could join" in dispatch's cache): after a workload, the live entries
# of Julia's method cache, those kept at the call's own types though their instance is compiled at a wider signature
# (cache_method's `cache_with_orig`: past MAX_UNSPECIALIZED_CONFLICTS matches, or a guard that would need a type
# variable), those with guards and the guards in all; and the methods with a fast path (METHOD_SIG_LATEST_ONLY).
# Counts, one run per mode (JULIA_MEMBERSHIP_MOVE1: 11 the guards by could join, 0 the guards in the world).
#   julia --project=<TraitWorld> q4.jl <workload: load|core|files>
using TraitWorld
work = get(ARGS, 1, "load")
files = work == "core" ? ("core.jl",) : work == "files" ? ("core.jl", "acceptance.jl", "operations.jl", "basetraits.jl", "bytype.jl") : ()
using Test
for f in files
    redirect_stdout(devnull) do
        Base.include(Module(Symbol(splitext(f)[1])), joinpath(pkgdir(TraitWorld), "test", f))
    end
end
include(joinpath(@__DIR__, "..", "..", "..", "tools", "cachecheck", "cachecheck.jl"))
opened(@nospecialize(t)) = t isa UnionAll ? opened(Base.unwrap_unionall(t)) : t isa Union ? (opened(t.a) || opened(t.b)) :
    t isa DataType ? (TraitWorld.istrait(t) || any(p -> p isa Type && opened(p), t.parameters)) : false
n = Ref(0); orig = Ref(0); withg = Ref(0); guards = Ref(0); atset = Ref(0); atset_g = Ref(0); atset_orig = Ref(0)
_cc_visit(Core.methodtable.cache.cache) do e
    e.max_world == typemax(UInt) || return
    mi = e.func
    mi isa Core.MethodInstance || return
    n[] += 1
    o = e.sig !== mi.specTypes
    g = length(e.guardsigs)
    orig[] += o; withg[] += g > 0; guards[] += g
    # an instance compiled at a signature that names a set (the method compiled once at a set)
    if opened(mi.specTypes)
        atset[] += 1; atset_orig[] += o; atset_g[] += g
    end
end
fast = Ref(0); nm = Ref(0)
Base.visit(Core.methodtable) do m
    nm[] += 1
    fast[] += m.dispatch_status & 0x2 != 0
end
cc = cachecheck(; verbose = false)
println("Q4 $work move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": cache entries $(n[]), kept at the call's own types $(orig[]), with guards $(withg[]), guards $(guards[]); ",
        "instances at a set's signature $(atset[]) (kept at the call's types $(atset_orig[]), guards $(atset_g[])); methods $(nm[]), with a fast path $(fast[]); cachecheck stale $(cc.stale)")
