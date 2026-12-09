# The library test fullytyped.jl:268-269 (a recursion cycle through plain code) alone: run on the FT-3 trees and on the parent
#     julia --project=<library tree> cycle.jl
using TraitWorld, Test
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
r = try CycleTyped71.f(Any[1], 3); "no error" catch e; typeof(e) end
println("call: ", r)
println("report: ", isfullytyped(fully_typed(CycleTyped71.f, (Vector{Any}, Int))))
