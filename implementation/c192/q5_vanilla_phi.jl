# C-192 q5 (E-615): the scan's one site outside the inliner's declared-result path in q4 (Base's `open_flags`'s keyword
# body at (Bool, Bool, Nothing, Bool, Nothing)), on this tree's plain code and on vanilla Julia: is it Julia's own?
#     julia q5_vanilla_phi.jl         (no project)
include(joinpath(@__DIR__, "scan", "phiscan.jl"))
println("# q5: julia ", Base.GIT_VERSION_INFO.commit_short, " ", VERSION)
body = Base.bodyfunction(only(methods(Base.open_flags)))
src, rt = only(Base.code_typed(body, (Bool, Bool, Nothing, Bool, Nothing, typeof(Base.open_flags))))
for (i, T, v, vt, cls) in PhiScan.scan_code(src; tested = true)
    println("  ", cls, ": stmt ", i, " φ :: ", T, " value ", v, " :: ", vt)
    println("    ", src.code[i])
    v isa Core.SSAValue && println("    the value: ", v.id, ": ", src.code[v.id], " :: ", src.ssavaluetypes[v.id])
end
for (i, st) in enumerate(src.code)
    println("    ", i, ": ", first(string(st), 120), " :: ", src.ssavaluetypes[i])
end
println("q5: done")
