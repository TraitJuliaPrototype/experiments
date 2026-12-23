# Gate (compiler §4.5, §4.9; finding 497; the review of m368): `Type`'s parameter and a variable that two invariant
# positions fix compare by the declared types: `Union{X, S}` with S in X is another type than X and than `Union{X, T}`.
#     julia --project=<TraitWorld> n208_type_values_declared.jl   fails on `next`, m368 (8a48c036c7) and their merge with m424
# project: TraitWorld
using TraitWorld, Test
@trait P208; struct S208 end; struct T208 end; @implement P208 S208; @implement P208 T208
const A = Union{S208,P208}; const B = Union{T208,P208}; call(f, x...) = Base.invokelatest(f, x...)
struct F208{T} end
mk(::Type{T}) where {T} = F208{T}; id(::Type{T}) where {T} = T
@test !(B isa Type{A}) && !(Type{B} <: Type{A}) && B isa Type{B} && P208 isa Type{<:P208} && B isa Type{<:P208}
for T in (A, B, P208, A, B); @test call(mk, T) === F208{T} && call(id, T) === T; end
h(::Type{A}) = 1; h(::Type{B}) = 2; h(::Type{P208}) = 3
@test (call(h, A), call(h, B), call(h, P208), call(h, A)) == (1, 2, 3, 1)
s(::Vector{T}, ::Vector{T}) where {T} = 1; s(::Vector, ::Vector) = 2
@test call(s, P208[], A[]) == call(s, A[], P208[]) == call(s, A[], B[]) == 2 && call(s, A[], A[]) == 1
r(::Vector{T}, ::T) where {T} = T
@test call(r, P208[], S208()) === P208                  # (a member beside the fixed variable still counts)
a = A[S208()]
@test convert(Vector{P208}, a) isa Vector{P208} && convert(Vector{B}, a) isa Vector{B} && append!(B[], a) isa Vector{B} && length(vcat(a, P208[T208()])) == 2
println("n208_type_values_declared: OK")
