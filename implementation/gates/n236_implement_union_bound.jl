# Gate for findings 525 and 558 (lowering §3, traits §5.10): an `@implement` whose variable has a union in its bound declares the types its
# pattern names; and a membership that widens a checked operation's result within the declared set is accepted.
#     julia --project=<TraitWorld> n236_implement_union_bound.jl          fails with TraitWorld e5e2a9a
# project: TraitWorld
using TraitWorld, Test
@trait Q; @trait P{T}
@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}
@implement Q Pair{T,T} where {T<:Union{AbstractFloat,Int}}
@implement P{T} Vector{T} where {T<:Union{AbstractFloat,Int}}
f(::Q) = 1; f(::Any) = 2
@test [f(x) for x in (Float64[], Int[], AbstractFloat[], Float32[], String[], 1.0 => 2.0, 1 => 2, 1 => 2.0)] == [1, 1, 1, 1, 2, 1, 1, 2]
@test Vector{Float64} <: P{Float64} && !(Vector{Float64} <: P{AbstractFloat})
@trait Q2; struct A; v::Int; end; struct B; v::Float64; end; struct S1; u::Union{A,B}; end
@implement Q2 A
idq(x::Q2) = x; idq(x) = A(1)
@trait Src begin; pick(::Self)::Q2; end
pick(s::S1) = idq(s.u)
@implement Src S1
@implement Q2 B
@test pick(S1(B(2.5))).v === 2.5
println("n236_implement_union_bound: OK")
