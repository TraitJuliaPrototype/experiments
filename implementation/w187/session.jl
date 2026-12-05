# W-187 (traits L-64): Revise and memberships. A module under Revise declares two memberships in a file; the
# file is edited to remove one and to change the other's trait; Revise's revision takes back the removed one
# and the changed one moves, through the declaration's mark (traits §5.13). The module is revised in Revise's
# mode `:eval`, as a package is (`includet`'s default evaluates method definitions only).
#     julia --project=experiments/implementation/w187/env experiments/implementation/w187/session.jl
using Revise, TraitWorld
dir = mktempdir(joinpath(@__DIR__, "logs"); cleanup = false)
file = joinpath(dir, "RM.jl")
write(file, """
module RM
using TraitWorld
__revise_mode__ = :eval
@trait A
@trait B
struct S1 end
struct S2 end
@implement A S1
@implement A S2
end
""")
includet(file)
println("marks: ", [m.sig for m in methods(getglobal(RM, Symbol("#implement#")))])
ok(c, msg) = (println(c ? "PASS " : "FAIL ", msg); c)
r = Bool[]
push!(r, ok(RM.S1 <: RM.A && RM.S2 <: RM.A, "both memberships declared"))
sleep(1.1)
write(file, """
module RM
using TraitWorld
__revise_mode__ = :eval
@trait A
@trait B
struct S1 end
struct S2 end
@implement B S2
end
""")
sleep(1.5)
Revise.revise(; throw = true)
mk = getglobal(RM, Symbol("#implement#"))
println("marks after: ", [m.sig for m in methods(mk)], "  S2 <: B: ", Base.invokelatest(<:, RM.S2, RM.B))
push!(r, ok(!(Base.invokelatest(<:, RM.S1, RM.A)), "the removed declaration's membership is taken back"))
push!(r, ok(!(Base.invokelatest(<:, RM.S2, RM.A)) && Base.invokelatest(<:, RM.S2, RM.B), "the changed declaration's membership moved"))
println(all(r) ? "w187: OK" : "w187: FAIL")
