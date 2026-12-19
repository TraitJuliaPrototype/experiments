# debug: corpus row Z1's root cause `g_z1` returns Any (the record's chain stops at the call's result): the rows of
# `f(::Int)`'s record at the call of `g_z1` and their targets
using TraitWorld
const CC = Base.Compiler
row = include(joinpath(ARGS[1], "z1_unpassed_callee.jl"))
include_string(Main, String(split(row.package, "module MR_PZ1B")[1]))   # (package A only: B is refused by its check, as the row expects)
world = Base.get_world_counter()
f = Main.MR_PZ1A.f
mi = CC.specialize_method(Base._methods_by_ftype(Tuple{typeof(f), Int}, 1, world)[1])
fully_typed(f, (Int,))
q = TraitWorld._SessionRecords(world)
r = q(mi)
println("record of ", mi, ": ", r === nothing ? "none" : "rows $(length(r.rows))")
r === nothing && exit()
for row in r.rows
    println("  pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " below ", row.below, " callee ", row.callee, " origin ", row.origin)
    for t in row.targets
        println("    -> ", typeof(t), " ", t isa CC.CallRecord ? (t.mi, t.constframe) : t isa Core.CodeInstance ? CC.get_ci_mi(t) : t)
    end
end
println("result origins: ", r.result)
s = TraitWorld._record_sites(Tuple{typeof(f), Int}, world)
for x in s.sites; println("site ", x.call, " | ", join(x.cause, " <- ")); end
