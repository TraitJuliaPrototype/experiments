# m510 (E-885): finding 495's order step where the set that joins is a derived pattern: `P{T} where T<:R` is in `Q`, and it is
# the element's membership in R that puts `P{HT}` under `Q`. The methods made before must answer as those made after.  order.jl
using TraitWorld
@trait Q; @trait R; @trait P{E}; struct HT end; struct M end; struct A end; struct B end
call(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
@implement P{HT} M
@implement Q B
a(x::P{HT}) = 1; a(x::Union{Q,A}) = 2
b(x::Union{Q,A}) = 2; b(x::P{HT}) = 1
v(x::Vector{<:P{HT}}) = 1; v(x::Vector{<:Union{Q,A}}) = 2
ca(x) = a(x); cb(x) = b(x); call(ca, M()); call(cb, M())
ans() = (call(a, M()), call(b, M()), call(ca, M()), call(cb, M()), call(v, [M()]), M() isa Q)
println("before        ", ans())
@implement Q P{T} where {T<:R}
println("the family    ", ans())
@implement R HT
a2(x::P{HT}) = 1; a2(x::Union{Q,A}) = 2; b2(x::Union{Q,A}) = 2; b2(x::P{HT}) = 1
new = (call(a2, M()), call(b2, M())); r = ans()
println("the element   ", r, ", new methods ", new, r[1:5] == (new[1], new[2], new[1], new[2], new[1]) && r[6] ? "   right" : "   WRONG")
delete_membership(R, HT)
println("taken back    ", ans(), ans() == (1, 1, 1, 1, 1, false) ? "   right" : "   WRONG")
