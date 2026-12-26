# a member in the last arguments of a varargs method, at a type that forgets it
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
@noinline pick(n::Int, @nospecialize(xs...)) = loud(xs[n + 1]::Animal)
const HOLD = Base.RefValue{Any}(nothing)
run_(n::Int) = (HOLD[] = Pet(n); pick(n, HOLD[], Dog(n)))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
