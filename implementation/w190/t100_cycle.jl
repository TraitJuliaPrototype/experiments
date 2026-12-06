# T-100's recursion cycle: a method in fully typed mode and a plain method call each other, and the plain one passes a
# value typed `Any` to a method with one method that specializes (a call only the optimizer leaves to dispatch).
# Does `@enforce_fully_typed` raise, and does `fully_typed` report?
using TraitWorld
module PC
@noinline hh(x) = x
function g(v::Vector{Any}, n::Int)
    n <= 0 && return 0
    return hh(v[1])::Int + Main.FC.f(v, n - 1)
end
end
module FC
using TraitWorld
import ..PC
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : PC.g(v, n - 1)
end
raised = try FC.f(Any[1], 3); false catch e; e isa TraitWorld.NotFullyTypedError || rethrow(); true end
r = fully_typed(FC.f, (Vector{Any}, Int))
println("cycle: raises ", raised, ", report fully typed ", isfullytyped(r), ", sites ", length(r.sites))
