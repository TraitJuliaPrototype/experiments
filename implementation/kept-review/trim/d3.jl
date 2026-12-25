# d1, not inlined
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
struct Held; a::Animal; end
@noinline hears(h::Held) = loud(h.a)
function (@main)(args::Vector{String})
    n = length(args)
    println(Core.stdout, hears(Held(Pet(n))))
    return 0
end
