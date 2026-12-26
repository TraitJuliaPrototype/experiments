# the same, the branch in a callee inferred at the constant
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
kind(d::Dog) = 1; kind(d::Pet) = 2; kind(d::Cat) = 3
Base.@constprop :aggressive put(k::Int, n) = k == 1 ? Held(Dog(n)) : k == 2 ? Held(Cat(n)) : Held(Dog(n))
run_(n::Int) = (h = Held(Pet(n)); loud(put(kind(h.a), n).a))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
