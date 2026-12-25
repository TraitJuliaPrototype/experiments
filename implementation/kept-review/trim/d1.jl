# finding 955: a member that no round counts. `hears` splits over the members counted so far, `Dog`; its code is interpreted at a value that holds a `Pet{Int}`
# (semi-concrete interpretation), takes no branch and raises; inlined, the `Held` is never made, so no place forgets the `Pet{Int}`, and no round begins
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
hears(h::Held) = loud(h.a)
function (@main)(args::Vector{String})
    n = length(args)
    println(Core.stdout, hears(Held(Pet(n))))
    return 0
end
