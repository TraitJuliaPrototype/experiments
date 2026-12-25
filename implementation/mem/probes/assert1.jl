# a value read at an abstract type that is no trait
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
mutable struct Held; a::Animal; end
const KEEP = Ref{Animal}(Dog(1))
abstract type Beast end
struct Cow{T} <: Beast; x::T; end
legs(c::Cow{T}) where {T} = 80
@implement Animal Cow{T} where {T}
Main.loud(c::Cow) = 81
run_(n::Int) = (v = Any[Cow(n)]; h = Held(v[1]::Beast); loud(h.a))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
