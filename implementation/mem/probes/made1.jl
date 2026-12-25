# a value that C code makes, of a type nothing in the program names: to be refused, with the function's name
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
struct Hen{T}; x::T; end
legs(p::Hen{T}) where {T} = 80
@implement Animal Hen{T} where {T}
loud(d::Hen{T}) where {T} = sizeof(T)   # (a method without a parameter is right without a count: its code takes every member)
mutable struct Held; a::Animal; end
const KEEP = Ref{Animal}(Dog(1))
run_(n::Int) = (x = ccall(:jl_load_, Any, (Any, Any), Main, "none"); n > 5 ? loud(x::Animal) : 0)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
