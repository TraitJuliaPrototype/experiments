# W-195a debug: the record oracle's first `settled` line on next (f294-p1b): Base.invoke_interp_compiler's call of
# typename at pc 35. After p1b's workload, its kept code at that pc, the types, and the record's rows with their targets.
#     JULIA_RECORD_SESSION=1 julia typename.jl <p1b.jl>
include(joinpath(@__DIR__, "..", "..", "..", "tools", "oracles", "recordcode.jl"))
RecordCode.keep_code!()
const CC = Base.Compiler
Base.include(Main, ARGS[1])
for m in methods(Base.invoke_interp_compiler), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    ci = mi.cache
    rec = CC.call_record(ci); src = RecordCode.kept_code(ci)
    (rec === nothing || src === nothing) && continue
    println("== ", mi, " owner ", ci.owner, " bits ", CC.decode_effects(ci.ipo_purity_bits))
    for i in 1:length(src.code)
        fr = RecordCode.frames(src.debuginfo, i)
        fr[1][2] in (33, 34, 35, 36) || continue
        println("  ", i, " pc ", fr[1][2], " depth ", length(fr), " :: ", src.ssavaluetypes[i], "  ", src.code[i])
    end
    for r in rec.rows
        r.pc in (34, 35, 36) || continue
        println("  row ", r.pc, " kind ", r.kind, " flags ", string(r.flags; base = 16), " below ", r.below, " callee ", r.callee,
                " argtypes ", r.argtypes, " targets ", r.targets)
    end
    break
end
