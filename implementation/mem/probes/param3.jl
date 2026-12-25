# a member passed to an argument that does not specialize, of a method whose parameter is not known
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
@noinline heard(x::T, @nospecialize(y)) where {T} = y isa Animal ? loud(y) : 0
run_(n::Int) = (HOLD[] = n; heard(HOLD[], Pet(n)))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
