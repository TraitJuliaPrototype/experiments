# the cached instances of the three packages' own code that do not hold right after the load
using TraitTables, TraitCSV, TraitMakie
Base.visit(Core.methodtable) do m
    m isa Method && nameof(Base.moduleroot(m.module)) in (:TraitTables, :TraitCSV, :TraitMakie) || return
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            ci.owner === nothing && ci.max_world != typemax(UInt) && println("DEAD ", first(replace(string(mi), r"\s+" => " "), 200), " another holds: ", (x = mi.cache; h = false; while true; h |= x.owner === nothing && x.max_world == typemax(UInt); isdefined(x, :next) || break; x = x.next; end; h))
            isdefined(ci, :next) || break; ci = ci.next
        end
    end
end
