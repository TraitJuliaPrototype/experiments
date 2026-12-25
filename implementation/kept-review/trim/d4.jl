# d1 without the interpretation: a mutable `Held`, whose field no inference follows. `hears` is inlined, the `Held` is taken apart, and the `Pet{Int}` meets the split over `Dog` alone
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
hears(h::Held) = loud(h.a)
function (@main)(args::Vector{String})
    n = length(args)
    println(Core.stdout, hears(Held(Pet(n))))
    return 0
end
