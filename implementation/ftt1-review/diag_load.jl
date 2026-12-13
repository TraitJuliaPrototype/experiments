# The review of FT-T1, GT-42: does the walk at `using TraitWorld` invalidate code? Julia's invalidation log during the load.
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t = time(); using TraitWorld; t = time() - t
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
mis = filter(x -> x isa Core.MethodInstance, inv)
println("load ", round(t, digits = 3), " s; invalidation log entries ", length(inv), "; method instances ", length(mis), "; of them in TraitWorld's modules ",
        count(mi -> mi.def isa Method && startswith(string(Base.moduleroot(mi.def.module)), "TraitWorld"), mis))
for mi in mis[1:min(8, end)]
    println("  ", first(string(mi), 140))
end
