# fc1, E-608 (the cost): why a plain cycle's member loses `nodyncall` while its own code, re-derived alone, keeps no
# call. `isequal(::K, ::Any)` and `==(::K, ::WeakRef)` (Base: `==(w, v::WeakRef) = isequal(w, v.value)`) are inferred
# together, a recursion cycle; each member's bits and the calls its code as the session compiled it keeps (kept trees).
const CC = Base.Compiler
struct K end
gk(x::K, v::Vector{Any}) = isequal(x, v[1])
@assert precompile(gk, (K, Vector{Any}))
const DYNB = (Core._apply_iterate, Core.invoke, Core._call_latest, Core.invoke_in_world)
function keptcalls(ci)
    src = try Base._uncompressed_ir(ci, ci.inferred) catch; nothing end
    src isa Core.CodeInfo || return "(no trees kept)"
    out = String[]
    for st in src.code
        Meta.isexpr(st, :call) || continue
        f = try CC.singleton_type(CC.argextype(st.args[1], src, CC.VarState[])) catch; nothing end
        (f isa Core.Builtin && !(f in DYNB)) && continue
        push!(out, string(st))
    end
    return out
end
for tt in (Tuple{typeof(isequal), K, Any}, Tuple{typeof(==), K, WeakRef})
    m = Base._which(tt).method
    mi = CC.specialize_method(m, tt, Core.svec())
    if !isdefined(mi, :cache); println(tt, ": no code"); continue; end
    ci = mi.cache
    while true
        if ci.owner === nothing && ci.max_world == typemax(UInt)
            e = CC.decode_effects(ci.ipo_purity_bits)
            println(tt, ": nodyncall ", CC.is_nodyncall(e), "; calls its compiled code keeps: ", keptcalls(ci))
        end
        isdefined(ci, :next) || break
        ci = ci.next
    end
end
