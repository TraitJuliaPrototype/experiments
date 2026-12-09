# The library tests that fail on the parent too (verify.jl:224-229; fullytyped.jl:129; :268-269): what the check answers
using TraitWorld, Test
const _CC = Base.Compiler
lines = readlines(joinpath(dirname(dirname(pathof(TraitWorld))), "test", "verify.jl"))
i0 = findfirst(l -> startswith(l, "const _CC"), lines); i1 = findfirst(l -> startswith(l, "@testset \"closed check: the members by the types"), lines)
include_string(Main, join(lines[i0+1:i1-1], "\n"))
for f in (two9, passed9)
    r = _closed_members(f, (Int,))
    println(f, ": errors ", r.errors, " rounds ", r.rounds)
    for (X, ms) in r.members; println("   ", X, " => ", ms); end
end
# the cycle
module CyclePlain71
const P = parentmodule(@__MODULE__)
@noinline hh(x) = x
g(v::Vector{Any}, n::Int) = n <= 0 ? 0 : hh(v[1])::Int + P.CycleTyped71.f(v, n - 1)
end
module CycleTyped71
using TraitWorld
import ..CyclePlain71
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : CyclePlain71.g(v, n - 1)
end
r = fully_typed(CycleTyped71.f, (Vector{Any}, Int))
show(stdout, MIME"text/plain"(), r); println()
println("session sites: ", [s.call for s in r.session_sites])
println("runs: ", try CycleTyped71.f(Any[1], 3) catch e; typeof(e) end)
# warn once per signature
struct Holder; data::AbstractVector; end
sink(x) = x
@warn_not_fully_typed wtotal(h::Holder) = sum(sink, h.data)
h = Holder([1, 2])
@test_logs (:warn, r"@warn_not_fully_typed") wtotal(h)
println("second call:")
@test_logs wtotal(h)
