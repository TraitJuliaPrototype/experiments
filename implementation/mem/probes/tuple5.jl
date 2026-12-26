# a type forgotten in a tuple alone, whose elements are applied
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
loud2(d::Dog, k) = d.n; loud2(d::Pet, k) = 41; loud2(d::Cat, k) = 61
const TS = Tuple{Animal,Int}[(Dog(1), 1)]
run_(n::Int) = (push!(TS, (Pet(n), n)); loud2(TS[length(TS)]...))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
