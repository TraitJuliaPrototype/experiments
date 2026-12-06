# E-559 (a) (W-190, the plan §3): for each checked call of the loaded packages, the declared result, the result of
# the serving method's own instance (of its policy: the cached valid one, or inferred under that policy where none is
# cached) and plain reflection's (what the check reads today). Counts the calls whose own instance is outside the
# declared result where the plain frame is within: above 0 makes R0 fall back for those calls, with a tension.
#     julia --project=<a port> verdicts.jl <Package> [<Package> …]
using TraitWorld
for p in ARGS; @eval using $(Symbol(p)); end
const TW = TraitWorld
const CC = Base.Compiler
TW._sync_image_records!()
world = Base.get_world_counter()
n = 0; nodecl = 0; own_within = 0; own_outside = 0; plain_within = 0; inferred_here = 0; flips = 0
for recs in TW._CHECKED_LISTS, r in recs
    global n += 1
    sig = r.sig::DataType
    declared = TW._declared_result(r)
    declared === nothing && (global nodecl += 1; println("  no declared result: ", sig); continue)
    ms = Base._methods_by_ftype(sig, 1, world)
    (ms isa Vector && length(ms) == 1) || (println("  no single method: ", sig); continue)
    mm = ms[1]::Core.MethodMatch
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
    if own === nothing
        global inferred_here += 1
        interp = CC.NativeInterpreter(world; facts = pol == 1)
        oci = CC.typeinf_ext(interp, mi, CC.SOURCE_MODE_NOT_REQUIRED)
        own = oci isa Core.CodeInstance ? oci.rettype : Any
    end
    plain = Base.infer_return_type(r.op.f, Tuple{sig.parameters[2:end]...})
    own <: declared ? (global own_within += 1) : (global own_outside += 1)
    plain <: declared && (global plain_within += 1)
    if !(own <: declared) && plain <: declared
        global flips += 1
        println("  FLIP: ", sig, "  declared ", declared, "  own ", own, "  plain ", plain, "  policy ", pol)
    elseif own != plain
        println("  differ (same verdict): ", sig, "  declared ", declared, "  own ", own, "  plain ", plain)
    end
end
println("fallbacks to the plain frame (GT-35): ", length(TW._PLAIN_FALLBACK)); for (k, v) in TW._PLAIN_FALLBACK; println("  fallback: ", k, " plain ", v); end
println("E-559 (a) ", join(ARGS, "+"), ": checked calls ", n, "; no declared result ", nodecl,
        "; own instance within ", own_within, ", outside ", own_outside, " (inferred here ", inferred_here,
        "); plain within ", plain_within, "; verdicts that change ", flips)
