# as b1, by an operation of the trait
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
loud(d::Dog) = "dog"
loud(d::Pet) = "pet"
Base.@constprop :aggressive look(a::Vector{Animal}, i::Int, k::Int) = k == 1 ? legs(a[i]) : k == 2 ? length(string(k)) : 0
@noinline one(v::Vector{Animal}, i) = look(v, i, 1)
@inline two(v::Vector{Animal}, i) = look(v, i, 1)
@noinline three(v::Vector{Animal}, i) = two(v, i) + 1
function (@main)(args::Vector{String})
    v = Animal[Dog(4), Pet(length(args))]
    println(Core.stdout, one(v, 1), " ", one(v, 2))
    println(Core.stdout, three(v, 1), " ", three(v, 2))
    return 0
end
