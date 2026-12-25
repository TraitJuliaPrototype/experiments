# as a2, one signature
using TraitWorld
const Ints = Callable{Tuple{Int}, Int}
struct Inc end
(::Inc)(x::Int) = x + 1
@implement Callable Inc
at_ints(f::Ints, x::Int) = compiled_for(f)(x)
tripled(x::Int) = 3x
mutable struct Held; f::Function; end
@noinline held(h::Held) = h
handed(n::Int) = at_ints(held(Held(tripled)).f::Ints, n)
function (@main)(args::Vector{String})
    println(Core.stdout, handed(length(args) + 2)::Int)
    return 0
end
