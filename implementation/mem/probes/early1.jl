# the split's function is run at the program's top level: the build's process infers it by the closed rules before the first round, with no member counted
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
@noinline early(a::Animal) = loud(a)
const AT_LOAD = early(Dog(1))
run_(n::Int) = early(Held(Pet(n)).a) + AT_LOAD - 1
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
