# The review of stage c192, probe r6 (open issue 301): which pass leaves `readtable`'s φ typed `CSVColumn` with `nothing`
# on two edges in the build's check of the table program. The reading: `adce_pass!` narrows a φ whose every use is a π
# to the join of the π's types and drops each incoming value that cannot meet that type; on `next` the drop asks
# `may_intersect` (true at a set, `negative_fold_blocked`) where vanilla asks `hasintersect`. So the φ is narrowed to
# `CSVColumn` and `nothing` stays. Printed: the two answers for `Nothing` and `CSVColumn`; every use of each φ the scan
# names, in the check's code of `readtable`.
#     julia --project=<w156/env_demo> r6_readtable.jl <table.jl>
include(joinpath(@__DIR__, "..", "c192", "scan", "phiscan.jl"))
const CC = Base.Compiler
println("# r6: julia ", Base.GIT_VERSION_INFO.commit_short)
app = abspath(ARGS[1]); empty!(ARGS)
Base.include(Main, app)
const COL = Main.TraitCSV.CSVCore.CSVColumn
println("hasintersect(Nothing, CSVColumn) = ", CC.hasintersect(Nothing, COL),
        "; may_intersect(Nothing, CSVColumn) = ", isdefined(CC, :may_intersect) ? CC.may_intersect(Nothing, COL) : "(none)")
mainmi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(Main.main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
CC.closed_check(Any[mainmi], world, nothing; keep)
uses(src, i) = [j for (j, st) in enumerate(src.code) if occursin(Regex("%$i(?![0-9])"), string(st))]
for ci in keep.codes
    m = CC.get_ci_mi(ci)
    (m.def isa Method && m.def.name === :readtable) || continue
    src = ci.inferred
    src isa Core.CodeInfo || continue
    for (i, T, v, vt, cls) in PhiScan.scan_code(src)
        println("site: statement ", i, " ", src.code[i], " :: ", src.ssavaluetypes[i], " (", cls, ")")
        for j in uses(src, i)
            println("  used at ", j, ": ", first(string(src.code[j]), 160), " :: ", src.ssavaluetypes[j])
        end
    end
end
CC.closed_drop!(keep, world)
println("r6: done")
