# Finding 626: a type object that is in two sets is not `isa` their intersection.
using TraitWorld
@trait Q; @trait R; struct A end; struct B end; @implement Q B; @implement R B; const QR = Core.All{Q,R}; mutable struct H; x::QR; end
@eval (@implement Q Type{A}; @implement R Type{A})
println("A isa Q ", A isa Q, ", A isa R ", A isa R, ", A isa All{Q,R} ", A isa QR, ", Type{A} <: All{Q,R} ", Type{A} <: QR, ", a field of it: ", try Base.invokelatest(H, A); "takes it" catch e; nameof(typeof(e)) end)
