# T-100's recursion cycle, within one policy: in a module compiled by facts with owner-only functions, a method in
# fully typed mode and an owner-only function call each other. The owner-only function's call at `Any` is a fact
# (settled: only its owner adds methods), and the optimizer leaves it to dispatch (its one method specializes).
using TraitWorld
module OC
using TraitWorld
Base.Experimental.@compiler_options facts=true owner_only=true
@noinline hh(x) = x
function g(v::Vector{Any}, n::Int)
    n <= 0 && return 0
    return hh(v[1])::Int + f(v, n - 1)
end
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : g(v, n - 1)
end
raised = try OC.f(Any[1], 3); false catch e; e isa TraitWorld.NotFullyTypedError || rethrow(); true end
r = fully_typed(OC.f, (Vector{Any}, Int))
println("cycle2: raises ", raised, ", report fully typed ", isfullytyped(r), ", sites ", length(r.sites))
