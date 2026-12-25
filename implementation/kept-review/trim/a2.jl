# a1 with a member the first round has: `Inc`, a concrete member. `tripled` is found by the first round's code
using TraitWorld
const Floats = Callable{Tuple{Float64}, Float64}; const Ints = Callable{Tuple{Int}, Int}
struct Inc end
(::Inc)(x::Int) = x + 1
@implement Callable Inc
at_floats(f::Floats, x::Float64) = compiled_for(f)(x)
at_ints(f::Ints, x::Int) = compiled_for(f)(x)
doubled(x::Float64) = 2x
tripled(x::Int) = 3x
mutable struct Held; f::Function; end
@noinline held(h::Held) = h
handed(n::Int) = at_floats(Floats[doubled][1], Float64(n)) + at_ints(held(Held(tripled)).f::Ints, n)
function (@main)(args::Vector{String})
    println(Core.stdout, handed(length(args) + 2)::Float64)
    return 0
end
