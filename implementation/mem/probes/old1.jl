# the old value that `replacefield!` and `modifyfield!` return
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
mutable struct At; @atomic a::Any; end
run_(n::Int) = (x = At(Pet(n)); r = replacefield!(x, :a, x, Dog(1), :monotonic, :monotonic); loud(r.old::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
