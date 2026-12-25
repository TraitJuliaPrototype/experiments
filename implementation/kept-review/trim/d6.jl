# d4 by an operation of the trait
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet) = 41
mutable struct Held; a::Animal; end
hears(h::Held) = legs(h.a)
function (@main)(args::Vector{String})
    n = length(args)
    println(Core.stdout, hears(Held(Pet(n))))
    return 0
end
