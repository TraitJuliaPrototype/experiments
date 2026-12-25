# a call that no answer resolves, in a branch that inference does not ask, its call giving `Any` already, gives a member that nothing else makes: refused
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
make(n::Int) = Pet(n)
const F = Base.RefValue{Any}(make)
const OUT = Base.RefValue{Any}(Dog(1))
@noinline first_(::Int, n::Int) = OUT[]
@noinline first_(::String, n::Int) = F[](n)
run_(n::Int) = loud(first_(n > 5 ? 1 : "a", n)::Animal)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
