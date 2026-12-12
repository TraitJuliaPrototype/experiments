# FT-S3: row Z10's three packages, step by step (diagnosis)
using TraitWorld
const TW = TraitWorld
src = read(joinpath(@__DIR__, "..", "must-refuse", "rows", "z10_residual_two_hops.jl"), String)
r = Base.include(Module(), joinpath(@__DIR__, "..", "must-refuse", "rows", "z10_residual_two_hops.jl"))
parts = split(r.package, r"(?=^module )"m)
for p in parts
    strip(p) == "" && continue
    try include_string(Main, p) catch e; println("ERROR ", first(sprint(showerror, e), 400)); end
end
for M in (:MR_PZ10A, :MR_PZ10B)
    isdefined(Main, M) || continue
    mod = getglobal(Main, M)
    println(M, ": mark ", isdefined(mod, :__tw_check_passed__) ? mod.__tw_check_passed__[] : "none")
end
println("residuals in Main: ", isdefined(Main, :__tw_residuals__) ? [(x[1].name, x[2], x[4]) for x in Main.__tw_residuals__] : "none")
for M in (:MR_PZ10A, :MR_PZ10B)
    mod = getglobal(Main, M)
    res = Any[]
    rep = check_fully_typed(mod; own = true, residuals = res)
    for c in rep.methods
        println(M, " ", c.method.name, ": faults ", [f.what for f in c.faults], "; rests ", c.rests_on)
    end
    println(M, " residuals: ", [(x[1].name, x[2], x[4]) for x in res])
end
if isdefined(Main, :MR_PZ10C)
    TW._CODES_PROBE[] = Any[]; empty!(TW._SETTLED_PROBE)
    rep = check_fully_typed(Main.MR_PZ10C; own = true)
    println("C settled: ", [(x[2], x[3].name) for x in TW._SETTLED_PROBE])
    for c in rep.methods
        println("C ", c.method.name, ": faults ", [f.what for f in c.faults], "; rests ", c.rests_on)
    end
end
