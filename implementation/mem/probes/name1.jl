# a member read by the field's name where the code does not know the name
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
mutable struct Slot; x::Any; y::Int; end
@noinline field(s::Slot, f::Symbol) = getfield(s, f)
@noinline put_(s::Slot, f::Symbol, @nospecialize(v)) = (setfield!(s, f, v); s)
run_(n::Int) = loud(field(put_(Slot(1, 2), n > 5 ? :y : :x, Pet(n)), n > 5 ? :y : :x)::Animal)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
