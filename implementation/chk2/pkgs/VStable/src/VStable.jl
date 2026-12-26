"What later members, and code inferred before, could change in a verdict: a sort, a type test, an operation in a generator, `sum` of a closure, a member's iteration."
module VStable
using TraitWorld
@enforce_fully_typed @trait_module
export middle, kinds, spread, scaled, gather

function middle(v::Vector{T})::T where {T<:FloatLike}
    isempty(v) && throw(ArgumentError("the middle of nothing"))
    return sort(v)[div(length(v) + 1, 2)]
end
(kinds(v::Vector{T}, x::FloatLike)::Int) where {T<:FloatLike} = x isa T ? 1 : x isa Float64 ? 2 : 3
function spread(xs::Vector{T}, ys::Vector{T})::T where {T<:FloatLike}
    mx = xs[1]
    return sum(x -> abs2(x - mx), xs) + sum((x - mx) * y for (x, y) in zip(xs, ys))
end
(scaled(v::Vector{T}, k::Float64)::Vector{T}) where {T<:FloatLike} = T[x * oftype(x, k) for x in v]
function gather(items::Iterable{T})::Vector{T} where {T}
    v = T[]
    for x in items
        push!(v, x)
    end
    return v
end
end
