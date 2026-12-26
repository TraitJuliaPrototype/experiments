# a tuple at a field whose element is the trait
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
struct Row; p::Tuple{Animal,Int}; end
run_(n::Int) = loud(Row((Pet(n), 1)).p[1])
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
