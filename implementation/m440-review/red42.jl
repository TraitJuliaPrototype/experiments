# m440-review (E-866), seed 42 of rand.jl by hand: a crash of compiled code after a membership.      red42.jl <steps>
using TraitWorld; @trait Q1; @trait Q2 <: Q1; @trait R1; @trait R2; struct H1 end; struct H2 end; struct H3 end
struct D{T<:Q1}; x::Int; end; struct E{T<:R1}; x::Int; end
f() = D{Vector{H2}}; f2() = E{Vector{H2}}
q(f) = try string(Base.invokelatest(f)) catch e; string(typeof(e)) end
st(s) = (println(rpad(s, 48), q(f), " ", Vector{H2} <: Q1, "   ", q(f2), " ", Vector{H2} <: R1); flush(stdout))
C = ARGS[1]
'0' in C && st("none")
'1' in C && (@implement Q2 H1; @implement R2 H1; st("Q2 H1"))
@implement Q1 Vector{T} where {T<:Q2}; @implement R1 Vector{T} where {T<:R2}; '2' in C && st("Q1 Vector{T} where T<:Q2")
'3' in C && (@implement Q2 Int; @implement R2 Int; st("Q2 Int"))
'4' in C && (@implement Q2 H3; @implement R2 H3; st("Q2 H3"))
@implement R2 H2; st("R2 H2"); @implement Q2 H2; st("Q2 H2")
