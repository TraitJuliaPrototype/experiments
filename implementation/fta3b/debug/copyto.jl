# debug: the record's sites in Base's `_copyto_impl!(::Vector{Callback{…}}, …)` (`memoryref` at a union, array.jl:298), named
# by the record alone in gate n74's ODE programs: the on-demand record's rows there, and whether the session's code of the
# instance leaves a call to dispatch
using TraitWorld, TraitDifferentialEquations
const CC = Base.Compiler
const ODECore = TraitDifferentialEquations.ODECore
C = ODECore.Callback{Vector{Float64}, Float64, Vector{Float64}}
sig = Tuple{typeof(Base._copyto_impl!), Vector{C}, Int, Vector{C}, Int, Int}
world = Base.get_world_counter()
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
copyto!(C[], 1, C[], 1, 0)            # the session compiles the instance's callers as a program would
for facts in (true, false)
    rec, how = CC.call_record_on_demand(mi, world, facts)
    println("on demand, facts=", facts, ": ", how, rec === nothing ? "" : " rows $(length(rec.rows))")
    rec === nothing && continue
    for row in rec.rows
        row.pc in (40:62) || continue
        println("  pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " callee ", row.callee, " argtypes ", row.argtypes)
    end
    ci = CC.record_code_of(mi, nothing, facts)
    println("  session code: ", ci === nothing ? "none" : string(CC.decode_effects(ci.ipo_purity_bits), " facts=", CC.ci_policy_facts(ci)))
end
for (ir, rt) in Base.code_ircode_by_type(sig)
    for (i, st) in enumerate(ir.stmts.stmt)
        Meta.isexpr(st, :call) && println("  plain code: a call left: ", i, " ", st)
    end
end
