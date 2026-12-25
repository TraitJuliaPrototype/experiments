# finding 951: two callers of one call at a constant in a round: the second reads the first's answer, and what it read of the members is noted nowhere; it is inlined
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
Base.@constprop :aggressive look(a::Vector{Animal}, i::Int, k::Int) = k == 1 ? loud(a[i]) : k == 2 ? string(k) : "none"
@noinline one(v::Vector{Animal}, i) = look(v, i, 1)
@inline two(v::Vector{Animal}, i) = look(v, i, 1)
@noinline three(v::Vector{Animal}, i) = string(two(v, i), "!")
function (@main)(args::Vector{String})
    v = Animal[Dog(4), Pet(length(args))]
    println(Core.stdout, one(v, 1), one(v, 2))
    println(Core.stdout, three(v, 1), three(v, 2))
    return 0
end
