# a value found again by its address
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
mutable struct Mut{T}; x::T; end
legs(p::Mut{T}) where {T} = 50
@implement Animal Mut{T} where {T}
loud(p::Mut) = 51
@noinline address(m) = pointer_from_objref(m)      # (or the object lies on the stack, without its type's tag)
run_(n::Int) = (m = Mut(n); GC.@preserve m loud(unsafe_pointer_to_objref(address(m))::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
