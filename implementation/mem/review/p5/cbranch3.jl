# the default member of each kind, by the set's operation (fully typed)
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
struct Kit; first::Animal; k::Int; end
const DOGKIT = Kit(Pet(Int8(1)), 1); const CATKIT = Kit(Cat(Int8(1), 2.0), 2)
@trait Shop begin
    kit(::Self)::Kit
end
struct A1{T}; x::T; end
kit(::A1{T}) where {T} = DOGKIT
@implement Shop A1{T} where {T}
struct B1{T}; x::T; end
kit(::B1{T}) where {T} = CATKIT
@implement Shop B1{T} where {T}
run_(n::Int) = (v = Shop[A1(n), B1(n)]; s = 0; for x in v; s += loud(kit(x).first); end; s)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
