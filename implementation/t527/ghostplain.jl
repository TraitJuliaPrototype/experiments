# t527 (finding 557): ghost.jl's program with an abstract type for the set: plain Julia raises.
abstract type R end; struct A; v::Int; end; struct S1 end; mutable struct Hx{V}; x::V; end
f(r) = (y = r.x::Union{R,A}; y isa A ? y.v : 0)
println(try f(Hx(S1())) catch e; typeof(e) end)
