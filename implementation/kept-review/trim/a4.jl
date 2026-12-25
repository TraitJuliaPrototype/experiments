# a set of a trait: `Dog` counts always, `Pet{Int}` from the second round on; the split is read at a constant, by a function that is inlined
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = (length(string(p.x)) + 40)::Int
@implement Animal Pet{T} where {T}
look(a::Animal, k::Int) = k == 1 ? legs(a) : k == 2 ? 2legs(a) : 0
over(a) = look(a, 1)
@noinline from(v::Vector{Animal}, i) = over(v[i])
function (@main)(args::Vector{String})
    v = Animal[Dog(4), Pet(length(args))]
    println(Core.stdout, from(v, 1), " ", from(v, 2))
    return 0
end
