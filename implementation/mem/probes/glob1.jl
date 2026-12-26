# modifyglobal!, through `@atomic`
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
swap(old, new) = new
global zoo::Animal = Dog(1)
run_(n::Int) = (Core.modifyglobal!(@__MODULE__, :zoo, swap, Pet(n), :monotonic); loud(zoo))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
