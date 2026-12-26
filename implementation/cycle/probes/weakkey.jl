# the code of WeakKeyDict's closures in the system image: is it there, and does it name `getkey` of an abstract dictionary?   (what DataStructures ends, ../logs/weakkey.log)
import Base: specializations
for m in Iterators.flatten((methods(lock), (which(T.instance isa Any ? T : T, Tuple{}) for T in ())))
    for mi in specializations(m)
        mi === nothing && continue
        occursin("getkey", string(mi.specTypes)) || continue
        c = isdefined(mi, :cache) ? mi.cache : nothing
        while c !== nothing
            println("lock: ", mi.specTypes, "  owner ", c.owner, " flags ", c.flags, " worlds ", c.min_world, ":", c.max_world == typemax(UInt) ? "open" : c.max_world, "  names getkey at: ", unique!(Any[e isa Core.CodeInstance ? e.def.specTypes : e isa Core.MethodInstance ? e.specTypes : e for e in c.edges if occursin("getkey", string(e))]))
            c = isdefined(c, :next) ? c.next : nothing
        end
    end
end
n = 0; for m in methods(getkey), mi in specializations(m); mi === nothing && continue; global n += 1; println("getkey: ", mi.specTypes, isdefined(mi, :cache) ? "  has code" : "  no code"); end
