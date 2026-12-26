# a member read back from its address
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
mutable struct Big{T} <: Any; x::T; end
legs(p::Big{T}) where {T} = 70
@implement Animal Big{T} where {T}
loud(d::Big) = 71
@noinline back(p::Ptr{Cvoid}) = loud(unsafe_pointer_to_objref(p)::Animal)
const KEPT = Base.RefValue{Any}(nothing)
run_(n::Int) = (b = Big(n); KEPT[] = b; back(pointer_from_objref(b)))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
