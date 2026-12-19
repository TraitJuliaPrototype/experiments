# debug: why an on-demand record differs from the session's code (B10's check)
const CC = Base.Compiler
struct Holder
    data::AbstractVector
end
nested(h::Holder) = deeper(h)
deeper(h::Holder) = first(h.data) + 1
world = Base.get_world_counter()
mi(f) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Holder}, 1, world)))
println("policy at facts: ", CC.mi_policy_facts_at(mi(deeper), true), " at plain ", CC.mi_policy_facts_at(mi(deeper), false))
r1 = CC.call_record_on_demand(mi(nested), world, true)
println("nested: ", r1[2])
ci = CC.record_code_of(mi(deeper), nothing, true)
println("deeper's code: ", ci === nothing ? "none" : (ci.rettype, CC.decode_effects(ci.ipo_purity_bits), CC.ci_policy_facts(ci), ci.owner))
let m = mi(deeper)
    c = m.cache
    while true
        println("  ci owner ", c.owner, " facts ", CC.ci_policy_facts(c), " rt ", c.rettype, " effects ", CC.decode_effects(c.ipo_purity_bits), " worlds ", c.min_world, ":", c.max_world)
        isdefined(c, :next) || break
        c = c.next
    end
end
interp = CC.NativeInterpreter(world; facts = true, mode = CC.CompileMode(CC.SESSION; record = :every))
result = CC.InferenceResult(mi(deeper), CC.typeinf_lattice(interp))
frame = CC.InferenceState(result, :local, interp)
CC.typeinf(interp, frame)
println("on demand: rt ", result.result, " effects ", result.ipo_effects, " encoded ", CC.encode_effects(result.ipo_effects), " vs ", ci === nothing ? "-" : ci.ipo_purity_bits)
println(CC.call_record_on_demand(mi(deeper), world, true)[2])
