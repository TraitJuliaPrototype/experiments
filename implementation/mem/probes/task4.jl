# a task of a closure the compiler made a constant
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
@inline made(n::Int) = (t = Task(() -> Pet(n)); schedule(t); loud(fetch(t)::Animal))
run_(n::Int) = made(3)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
