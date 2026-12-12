# The review of FT-S1 (2026-12-12): the package check's report for chosen rows (what was narrowed, what was not), and
# probe P4 (choice 6: a reading's Union{} with a fault that is no raise, in a plain module).
#     julia --startup-file=no --project=<TraitWorld tree> diag.jl X1 X7 …
using TraitWorld
const DIR = joinpath(@__DIR__, "rows")
for f in sort(readdir(DIR))
    r = Base.include(Module(), joinpath(DIR, f))
    r.id in ARGS || continue
    println("=== ", r.id, ": ", r.way)
    try
        mods = include_string(Main, replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed"))
        M = getglobal(Main, Symbol(match(r"module (\w+)", r.package).captures[1]))
        rep = Base.invokelatest(check_fully_typed, M; own = true)
        for c in rep.methods
            println("  entry ", c.method.name, ": fully typed ", isfullytyped(c), "; faults ", length(c.faults))
            for n in c.narrowed; println("    narrowed: ", first(n, 220)); end
            for x in c.rests_on; println("    rests on: ", first(x, 220)); end
            for x in c.faults; println("    fault: ", x.kind, " ", first(x.what, 200)); end
        end
    catch e
        println("  ERROR ", first(sprint(showerror, e), 400))
    end
end
println("=== P4 choice 6: Union{} at the stand-in, a branch fault that is no raise, in a plain module")
include_string(Main, """
module OwnP4
using TraitWorld
@enforce_fully_typed @trait_module
export conv4
function conv4 end
@declare conv4(::Type{T}, x)::T where {T}
end
module PlainP4
import ..OwnP4
struct Mine end
OwnP4.conv4(::Type{T}, m::Mine) where {T} = isbitstype(T) ? 1 : error("only a bits type")
end
""")
r = Base.invokelatest(check_declared, PlainP4)
println("  check_declared(PlainP4): within ", r.within, ", faults ", length(r.faults), [string(" ", v.kind) for v in r.faults]...)
println("  conv4(Float64, Mine()) = ", repr(Base.invokelatest(OwnP4.conv4, Float64, PlainP4.Mine())), " (declared ::T, T = Float64)")
