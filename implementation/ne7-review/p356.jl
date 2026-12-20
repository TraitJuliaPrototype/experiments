# The review of ne7, question 2 (finding 356): two packages checked in one world, P's frame inferred first by Q's check.
# P's entry `e1` calls P's internal `p1`, whose body makes a call no method takes; Q's entry calls `P356.p1(1)` (every
# argument a constant: Julia's own inference of the call, under the check's interpreter and cache owner). Modules in no
# fully typed mode, so that no check runs at their ends; `check_bounds` called by hand, in one world.
#     julia --project=<TraitWorld> p356.jl alone|afterQ
using TraitWorld
const B = TraitWorld.Bounds
include_string(Main, """
module P356
using TraitWorld
@trait_module
export e1
p1(x::Int) = (x + "one"; 1)
e1(x::Int)::Int = p1(x)
end
module Q356
using TraitWorld
using ..P356
@trait_module
export q1
q1(x::Int)::Int = P356.p1(1)
end
""")
TraitWorld._build_base()
w0 = Base.get_world_counter()
show_v(r) = for v in r.verdicts
    println("  ", v.method.name, ": ", v.verdict, [string(" | ", f.kind, ": ", first(string(f.what), 110)) for f in v.faults]...)
end
arm = ARGS[1]
wq = nothing
if arm == "afterQ"
    rq = check_bounds(Main.Q356)
    wq = sort(collect(keys(B.CACHE)))
    println("Q356 checked in world ", w0 == Base.get_world_counter() ? "w0" : "another")
    show_v(rq)
end
rp = check_bounds(Main.P356)
println("P356 (", arm, ") checked in world ", w0 == Base.get_world_counter() ? "w0" : "another", ": ",
        all(v -> v.verdict === :pass, rp.verdicts) ? "PASS" : "REFUSED")
show_v(rp)
println("worlds: w0 ", w0, ", the check's worlds ", sort(collect(keys(B.CACHE))), wq === nothing ? "" : string(" (after Q's check: ", wq, ")"),
        ", owners ", sort([k isa Tuple ? (Int(k[1]), string(k[2])) : (Int(k), "") for k in keys(B.OWNER)]), ", now ", Base.get_world_counter())
println("TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`))
exit(0)
