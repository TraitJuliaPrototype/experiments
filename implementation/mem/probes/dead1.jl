# a branch dead by the count: only a `Pet` makes the result a String, and only there is a `Cat` made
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
say(d::Dog) = 1; say(d::Pet) = "pet"; say(d::Cat) = 2.0
put(h::Held, n) = (x = say(h.a); x isa String ? Held(Cat(n)) : h)
run_(n::Int) = loud(put(Held(Pet(n)), n).a)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
