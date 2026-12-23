# t527 (finding 558): a membership whose check code is judged again at its declaration: the result `Union{A,B}` is within `Q` once `B` joined, asked
# in the declarer's world it is not, and the membership was refused.      judge.jl
using TraitWorld
@trait Q; struct A; v::Int; end; struct B; v::Float64; end; struct S1; u::Union{A,B}; end; struct S2; u::Union{A,B}; end
@implement Q A
idq(x::Q) = x; idq(x) = A(1)
@trait Src begin; pick(::Self)::Q; end
ask(what) = println(what, ": ", try eval(:(@implement Q B)); "accepted, pick(S(B)).v = " * string(Base.invokelatest(() -> pick(ARGS[1] == "call" ? S1(B(2.5)) : S2(B(2.5))).v)) catch e; first(sprint(showerror, e), 300) end)
if ARGS[1] == "call"; pick(s::S1) = idq(s.u); @implement Src S1; ask("through a call")
else; pick(s::S2) = s.u::Q; @implement Src S2; ask("through a typeassert"); end
