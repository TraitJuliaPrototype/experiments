# dead.jl <package…> : the packages loaded in this order; their own cached instances that do not hold after it, and Julia's log of what the load found wrong.
log = Base.Compiler.ReinferUtils.debug_method_invalidation(true)
for p in ARGS; Core.eval(Main, :(import $(Symbol(p)))); end
Base.Compiler.ReinferUtils.debug_method_invalidation(false)
const OWN = [:Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables, :Lab]
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld." => ""), n)
Base.visit(Core.methodtable) do m
    m isa Method && nameof(Base.moduleroot(m.module)) in OWN || return
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            ci.owner === nothing && ci.max_world != typemax(UInt) && println("DEAD\t", one(mi.specTypes, 150), "\tworlds ", ci.min_world, " ", ci.max_world, "\tcompiled ", ci.invoke != C_NULL, "\tother instance holds ", any(c -> c.max_world == typemax(UInt), (c = mi.cache; v = [c]; while isdefined(c, :next); c = c.next; push!(v, c); end; v)))
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
end
for (i, x) in enumerate(log === nothing ? [] : log); i <= 60 && println("LOG\t", one(x, 220)); end
