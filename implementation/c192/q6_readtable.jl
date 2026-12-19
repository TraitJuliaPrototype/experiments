# C-192 q6 (E-615): the scan's one disjoint site outside the inliner's declared-result path: TraitCSV's `readtable` in
# the build's check of the table program (a φ typed `CSVColumn` with an incoming `nothing`, CSVCore.jl:131). Its code
# around the site: the blocks, their predecessors, and each statement that names the φ or its incoming values; and the
# same method's session code (`code_typed`) for comparison.
#     julia --project=<w156/env_demo> q6_readtable.jl <table.jl>
include(joinpath(@__DIR__, "scan", "phiscan.jl"))
const CC = Base.Compiler
println("# q6: julia ", Base.GIT_VERSION_INFO.commit_short)
app = abspath(ARGS[1]); empty!(ARGS)
Base.include(Main, app)
mainmi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(Main.main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
function dump_site(src, i)
    ir = CC.inflate_ir(src)
    cfg = ir.cfg
    b = CC.block_for_inst(cfg, i)
    println("  φ at statement ", i, " in block ", b, " (preds ", cfg.blocks[b].preds, "): ", src.code[i], " :: ", src.ssavaluetypes[i])
    st = ir[Core.SSAValue(i)][:stmt]     # (edges as blocks)
    for k in 1:length(st.values)
        e = st.edges[k]; v = isassigned(st.values, k) ? st.values[k] : :undef
        eb = cfg.blocks[e]
        term = src.code[last(eb.stmts)]
        println("    edge from block ", e, " (stmts ", eb.stmts, ", preds ", eb.preds, "): value ", v, "; its terminator: ", term)
        # the condition of the terminator and what it tests
        if term isa Core.GotoIfNot && term.cond isa Core.SSAValue
            println("      condition ", term.cond, " = ", src.code[term.cond.id], " :: ", src.ssavaluetypes[term.cond.id])
        end
    end
    lo = max(1, first(cfg.blocks[max(1, b - 6)].stmts)); hi = min(length(src.code), i + 12)
    for j in lo:hi
        println("    ", j, ": ", first(string(src.code[j]), 150), " :: ", src.ssavaluetypes[j])
    end
end
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
CC.closed_check(Any[mainmi], world, nothing; keep)
for ci in keep.codes
    m = CC.get_ci_mi(ci)
    (m.def isa Method && m.def.name === :readtable) || continue
    src = ci.inferred
    src isa Core.CodeInfo || continue
    hits = PhiScan.scan_code(src)
    println("the check's code of ", m, ": ", length(hits), " site(s)")
    for (i, T, v, vt, cls) in hits
        dump_site(src, i)
    end
end
CC.closed_drop!(keep, world)
m = only(methods(Main.TraitCSV.CSVCore.readtable))
for (src, rt) in Base.code_typed(Main.TraitCSV.CSVCore.readtable, (String, UInt8, Vector{Main.TraitCSV.CSVCore.CSVColumn}))
    println("the session's code (", rt, "): ", length(PhiScan.scan_code(src; tested = true)), " site(s) with the tested classes: ",
            PhiScan.scan_code(src; tested = true))
end
println("q6: done")
