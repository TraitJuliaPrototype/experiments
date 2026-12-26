# a store to a field of an object known only by its family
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
mutable struct Slot{T}; k::T; a::Animal; end
struct Pen; ss::Vector{Slot}; end
run_(n::Int) = (s = Slot(1, Dog(1)); p = Pen(Slot[s, Slot("a", Dog(2)), Slot(1.5, Dog(2))]); setfield!(p.ss[1], :a, Pet(n)); loud(s.a))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
