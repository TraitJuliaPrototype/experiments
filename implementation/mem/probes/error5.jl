# a value that a store refuses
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
struct Hen{T}; x::T; end
hen(x) = x isa Hen ? 41 : 2
run_(n::Int) = (h = Core.compilerbarrier(:type, KEEP); try; setfield!(h, :x, Hen(n)); 0; catch e; e isa TypeError ? hen(e.got) : 1; end)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
