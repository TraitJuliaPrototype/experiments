# d4 with the object kept: its field is a place that stays (a control)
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
const KEEP = Ref{Any}(nothing)
function (@main)(args::Vector{String})
    n = length(args)
    h = Held(Pet(n)); KEEP[] = h
    println(Core.stdout, hears(h))
    return 0
end
