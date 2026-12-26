# a tree built by recursion, its leaves typed by the set (fully typed)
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
abstract type Tree end
struct Leaf <: Tree; a::Animal; end
struct Fork <: Tree; l::Union{Leaf,Fork}; r::Union{Leaf,Fork}; end
@noinline grow(k::Int, n::Int)::Union{Leaf,Fork} = k == 0 ? Leaf(Pet(n)) : k == 1 ? Leaf(Cat(n, 1.0)) : Fork(grow(k - 1, n), grow(k - 2, n))
@noinline total(t::Union{Leaf,Fork})::Int = t isa Leaf ? loud(t.a) : total(t.l) + total(t.r)
run_(n::Int) = total(grow(n + 3, n))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
