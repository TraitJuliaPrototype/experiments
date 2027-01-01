# the join of two problems' types (eltypes.jl's one difference), in full
using TraitWorld, TraitDifferentialEquations
decay!(du, u, p, t) = (@. du = -p * u; nothing)
g!(du, u, p, t) = (du[1] = -u[1]; nothing)
a = ODEProblem(decay!, [1.0], (0.0, 1.0), [1.0]); b = ODEProblem(g!, [1.0], (0.0, 1.0))
A, B = typeof(a), typeof(b)
println("names ", A.name.name, " ", B.name.name)
for i in eachindex(A.parameters); println("parameter ", i, ": ", A.parameters[i] === B.parameters[i] ? "same" : "differs: " * first(string(A.parameters[i]), 300) * "  |  " * first(string(B.parameters[i]), 300)); end
J = Base.typejoin(A, B); println("typejoin: ", first(string(J), 500))
println("A <: J ", A <: J, ", B <: J ", B <: J)
println("eltype [a, b]: ", first(string(eltype([a, b])), 200))
