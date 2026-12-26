# each member wrapped in a new one and put back in a vector of the same type (gate n299, "each item wrapped"): the set has no last member. Wrapped as often as asked for
using TraitWorld
@trait Src begin
    take_(::Self, ::Int)::Int
end
struct Con; u::Int; end
take_(s::Con, i::Int)::Int = s.u
@implement Src Con
struct Idx; end
take_(s::Idx, i::Int)::Int = i
@implement Src Idx
struct Twice{S <: Src}; s::S; n::Int; end
take_(s::Twice, i::Int)::Int = take_(s.s, i * s.n)
@implement Src Twice{S} where {S}
@noinline wrap!(out::Vector{Src}, xs::Vector{Src}) = (for x in xs; push!(out, Twice(x, 1)); end; nothing)
function run_(n::Int)
    xs = Src[Con(7), Idx()]
    for _ in 1:n
        out = Src[]; wrap!(out, xs); xs = out
    end
    return sum(x -> take_(x, 5), xs)
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(isempty(args) ? 1 : 25))
    return 0
end
