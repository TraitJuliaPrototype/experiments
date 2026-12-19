# w198: exploratory: the open sets of Base, Core and the library's BaseTraits, and their entries in force
using TraitWorld
const B = TraitWorld.BaseTraits
isopen(x) = x isa Type && (u = Base.unwrap_unionall(x); u isa DataType && ccall(:jl_is_open_set, Cint, (Any,), u) != 0)
for M in (Core, Base, B)
    for n in sort!(collect(names(M; all = true)))
        isdefined(M, n) || continue
        x = getglobal(M, n)
        isopen(x) || continue
        u = Base.unwrap_unionall(x)
        parentmodule(u) === M || continue
        es = ccall(:jl_set_entries_at, Any, (Any,), x)
        live = [e for e in es if getfield(e, :max_world) == typemax(UInt64)]
        println("SET ", M, ".", n, " contract=", TraitWorld.contract(x) === nothing ? "none" : "yes",
                " declaredset=", TraitWorld._is_declared_set(x), " entries=", length(live))
        for e in live
            println("   ", getfield(e, :member), "  at ", getfield(e, :instance), "  by ", getfield(e, :declarer), " recv ", getfield(e, :receiver), " fwd ", getfield(e, :by))
        end
    end
end
