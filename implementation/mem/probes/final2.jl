# a finalizer that the optimiser puts in line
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
mutable struct Res; n::Int; end
Base.@assume_effects :nothrow :notaskstate done(r::Res) = (KEEP[] = Pet(r.n); nothing)
use(n) = (r = Res(n); finalizer(done, r); nothing)
run_(n::Int) = (use(n); GC.gc(); loud(KEEP[]))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
