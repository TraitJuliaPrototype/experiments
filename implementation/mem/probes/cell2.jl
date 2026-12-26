# a field of an object known only by an abstract type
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
abstract type Keeper end
struct K1 <: Keeper; pet::Dog; end
struct K2{T} <: Keeper; pet::T; end
struct Pen; ks::Vector{Keeper}; end
run_(n::Int) = (p = Pen(Keeper[K1(Dog(1))]); push!(p.ks, K2(Pet(n))); loud(getfield(p.ks[2], :pet)::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
