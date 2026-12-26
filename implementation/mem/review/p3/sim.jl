# a simulation's step that captures a value known by its trait, in a typed field
# The common head of the review's programs: a set whose members are families, so a member counts only by use. `loud` is no operation (no declared
# result), `legs` is one. `forget`: a place that keeps no type. The members have fields of other types, so a value taken for another member shows
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + sizeof(T); loud(d::Pet{T}) where {T} = 41 + sizeof(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
struct Model; rhs::Callable{Tuple{Int,Int},Int}; k::Int; end
step(m::Model, u::Int)::Int = m.rhs(u, m.k)
@noinline model(a::Animal, k::Int)::Model = Model((u, t) -> u + t * legs(a), k)
run_(n::Int) = (a::Animal = n > 5 ? Dog(n) : Pet(n); m = model(a, 3); u = 1; for _ in 1:3; u = step(m, u); end; u)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
