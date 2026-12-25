# a member stored to an object made at a type whose parameter is not known, and read where the type is known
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
struct Cat{T}; x::T; end
legs(p::Cat{T}) where {T} = 60
@implement Animal Cat{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet) = 41; loud(d::Cat) = 61
mutable struct Bag{T}; t::T; y::Any; end
const HOLD = Base.RefValue{Any}(nothing)
@noinline bag(t::T) where {T} = Bag{T}(t, 0)
@noinline into(@nospecialize(b), @nospecialize(y)) = ((b::Bag).y = y; b)
@noinline open_(b::Bag{Int}) = loud(b.y::Animal)
run_(n::Int) = (HOLD[] = n; HOLD[] = into(bag(HOLD[]), Pet(n)); open_(HOLD[]::Bag{Int}))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
