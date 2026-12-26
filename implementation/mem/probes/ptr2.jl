# a value stored through a pointer to an element of a vector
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
const KEPT = Any[Dog(1)]
const ROOT = Base.RefValue{Any}(nothing)          # (a store through a pointer does not root the value)
run_(n::Int) = (ROOT[] = Pet(n); unsafe_store!(pointer(KEPT), ROOT[]); loud(KEPT[1]::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
