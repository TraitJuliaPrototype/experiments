# E-921, does the count end: types that grow through an open call, in plain code and at a trait
include("onepass.jl")
module G
using TraitWorld
@warn_not_fully_typed @trait_module
export Shape, area, Wrap, wrap, nest, anynest
@trait Shape begin area(s::Shape)::Float64 end
struct Wrap{S<:Shape}; s::S; end
@implement Shape Wrap{S} where {S<:Shape} begin area(w) = area(w.s) + 1.0 end
wrap(s::Shape)::Shape = Wrap(s)
function nest(s::Shape, n::Int)::Float64
    for _ in 1:n; s = wrap(s); end
    return area(s)
end
some(@nospecialize(x)) = x; mk(x::T) where {T} = Base.Some{T}(x)
function anynest(n::Int)::Int
    r = Ref{Any}(1); for _ in 1:n; r[] = mk(r[]); end
    return r[] isa Int ? 1 : 2
end
end
struct Circle; r::Float64; end
G.@implement G.Shape Circle begin G.area(c) = c.r end
prog1(n::Int) = G.nest(Circle(1.0), n)
prog2(n::Int) = G.anynest(n)
for v in check_bounds(G).verdicts; println(v.method.name, " ", v.verdict, " ", isempty(v.faults) ? "" : sh(v.faults[1].what, 200)); end
println(prog1(3), " ", prog2(3))
compare("nest", Tuple{typeof(prog1),Int}; detail = 6); compare("anynest", Tuple{typeof(prog2),Int}; detail = 6)
