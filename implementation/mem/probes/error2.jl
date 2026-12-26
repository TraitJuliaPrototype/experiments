# the same, its type forgotten nowhere else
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
@noinline want(x, ::Type{T}) where {T} = x::T
run_(n::Int) = (try; want(Pet(n), Core.compilerbarrier(:type, Dog)); 0; catch e; e isa TypeError ? loud(e.got::Animal) : 1; end)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
