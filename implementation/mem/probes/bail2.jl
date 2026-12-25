# a member stored by the branch of a call that inference did not ask, whose first branch gives `Any` already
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
mutable struct Slot; x::Any; end
mutable struct Slot2; x::Any; y::Int; end
run_(n::Int) = (s = n > 5 ? Slot(1) : Slot2(1, 2); s.x = Pet(n); loud(s.x::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
