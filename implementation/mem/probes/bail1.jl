# a member that a call gives whose first branch gives `Any` already, so that inference asks no other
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
const HOLD = Base.RefValue{Any}(nothing)
@noinline given(::Int, @nospecialize(y)) = HOLD[]
@noinline given(::String, @nospecialize(y)) = Base.RefValue{Any}(y)[]
run_(n::Int) = (HOLD[] = Dog(n); loud(given(n > 5 ? 1 : "a", Pet(n))::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
