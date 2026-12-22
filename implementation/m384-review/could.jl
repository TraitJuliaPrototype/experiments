# E-784, finding 402: a type expression's normal form in the could-join mode, and the quick answer against the full one.
#   julia could.jl        (release build)
could(f) = (l = ccall(:jl_set_membership_could, Cint, (Cint,), 1); try f() finally ccall(:jl_set_membership_could, Cint, (Cint,), l) end)
sub(a, b) = ccall(:jl_subtype, Cint, (Any, Any), a, b) != 0
decl(a, b) = ccall(:jl_subtype_declared, Cint, (Any, Any), a, b) != 0
join_(a, b) = ccall(:jl_could_join, Cint, (Any, Any), a, b) != 0
struct P1 end; struct P2 end; struct P3 end; struct W{T} end
const X = Base.Comparable
quick(a, b) = (r = Ref{Cint}(2); d = ccall(:jl_obvious_subtype, Cint, (Any, Any, Ptr{Cint}), a, b, r); d == 0 ? "abstains" : string(r[] != 0))
println("quick answer Any <: Comparable: ordinary ", quick(Any, X), ", could-join ", could(() -> quick(Any, X)), "; could Any join: ", join_(Any, X))
println("jl_subtype_declared(P1, Comparable): ordinary ", decl(P1, X), ", could-join ", could(() -> decl(P1, X)))
println("jl_subtype_declared(Any, Comparable): ordinary ", decl(Any, X), ", could-join ", could(() -> decl(Any, X)))
# full answer for Any through a place the quick one does not read
println("Tuple{Any} <: Tuple{Comparable} could-join: ", could(() -> sub(Tuple{Any}, Tuple{X})), "; Any <: Union{Comparable,P1}: ", could(() -> sub(Any, Union{X,P1})), "; W{Any} <: W{<:Comparable}: ", could(() -> sub(W{Any}, W{<:X})))
un(xs...) = (v = Any[xs...]; ccall(:jl_type_union, Any, (Ptr{Any}, Csize_t), v, length(v)))
u1 = un(P2, X); u2 = could(() -> un(P3, X))
println("Union{P2,Comparable} made in the ordinary mode: ", u1, "; Union{P3,Comparable} made in the could-join mode: ", u2, u2 === X ? "   (P3 is absorbed)" : "")
println("  P2 <: the first: ", P2 <: u1, "; P3 <: the second: ", P3 <: u2)
