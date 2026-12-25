# as a4, with loud's plain methods (no operation): the split is that of a call at a set argument, widened, at a constant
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
loud(d::Dog, k::Int) = k == 1 ? "dog" : "wau"
loud(d::Pet, k::Int) = k == 1 ? "pet" : "miau"
look(a::Animal, k::Int) = loud(a, k)
over(a) = look(a, 1)
@noinline from(v::Vector{Animal}, i) = over(v[i])
function (@main)(args::Vector{String})
    v = Animal[Dog(4), Pet(length(args))]
    println(Core.stdout, from(v, 1), " ", from(v, 2))
    return 0
end
