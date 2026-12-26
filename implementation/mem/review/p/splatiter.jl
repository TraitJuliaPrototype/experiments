# a container of the program's own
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
struct Mine; k::Int; end
Base.iterate(m::Mine, s::Int = 0) = s >= m.k ? nothing : ((s == 0 ? Pet(s) : Cat(s, 3.0)), s + 1)
Base.length(m::Mine) = m.k
@noinline all_(xs...) = (s = 0; for x in xs; s += both(x); end; s)
run_(n::Int) = all_(Mine(n + 2)...)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
