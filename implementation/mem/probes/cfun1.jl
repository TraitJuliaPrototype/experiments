# a value stored by a function that C calls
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
cb(x::Cint)::Cint = (KEEP[] = Pet(Int(x)); Cint(0))
run_(n::Int) = (ccall(@cfunction(cb, Cint, (Cint,)), Cint, (Cint,), n % Cint); loud(KEEP[]))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
