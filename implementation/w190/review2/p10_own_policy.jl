# Review 2, probe P10: R0's other choice counted on TraitTables with TraitCSV. For each checked call: the
# declared result, the result of the serving method's own valid instance (of its policy: what the reference's
# wording reads), and plain reflection's result (what the check reads today, and R0 keeps).
using TraitWorld
using TraitTables, TraitCSV
const TW = TraitWorld
TW._sync_image_records!()
world = Base.get_world_counter()
nodecl = 0; n = 0; own_within = 0; own_outside = 0; own_none = 0; plain_within = 0; differ = 0
for recs in TW._CHECKED_LISTS, r in recs
    global n += 1
    sig = r.sig::DataType
    declared = TW._declared_result(r)
    declared === nothing && (global nodecl += 1; println("  no declared result: ", sig, " trait ", r.trait, " op.result ", r.op.result); continue)
    mm = Base._methods_by_ftype(sig, 1, world)[1]
    pol = ccall(:jl_method_policy, Cint, (Any,), mm.method)
    mi = ccall(:jl_specializations_get_linfo, Ref{Core.MethodInstance}, (Any, Any, Any), mm.method, mm.spec_types, mm.sparams)
    own = nothing
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci isa Core.CodeInstance
        if ci.owner === nothing && ci.min_world <= world <= ci.max_world && ((ci.flags & 0x20) != 0) == (pol == 1)
            own = ci.rettype; break
        end
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    plain = Base.infer_return_type(r.op.f, Tuple{sig.parameters[2:end]...})
    own === nothing ? (global own_none += 1) : own <: declared ? (global own_within += 1) : (global own_outside += 1)
    plain <: declared && (global plain_within += 1)
    if own !== nothing && own != plain
        global differ += 1
        println("  differs: ", sig, "  declared ", declared, "  own instance ", own, "  plain ", plain)
    end
end
println("no declared result now: ", nodecl)
println("checked calls ", n, ": the method's own instance within the declared result ", own_within, ", outside ", own_outside,
        ", no valid instance ", own_none, "; plain reflection within ", plain_within, "; the two differ at ", differ)
