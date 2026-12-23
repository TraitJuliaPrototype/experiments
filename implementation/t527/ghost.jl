# t527: a value of a singleton type asserted to be of a union of a set and a type with a field; the code generator's crash (finding 557).    ghost.jl <n>
using TraitWorld
@trait R; struct A; v::Int; end; struct S1 end; mutable struct Hx{V}; x::V; end
fs = Any[(r) -> (y = r.x::Union{R,A}; y isa A ? y.v : 0),
         (r) -> (y = r.x::Union{R,A}; y.v),
         (r) -> (r.x::Union{R,A}).v,
         (r) -> (y = r.x; y isa R ? y.v : 0),
         (r) -> (y = r.x::R; y isa A ? y.v : 0),
         (r) -> (r.x::R).v]
f = fs[parse(Int, ARGS[1])]
println(Base.code_typed(f, (Hx{S1},))[1])
println(try f(Hx(S1())) catch e; typeof(e) end)
@implement R S1
println(try f(Hx(S1())) catch e; typeof(e) end)
