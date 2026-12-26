# P15: what generic code can ask of a variable's type that tells a type values have from a union or an abstract type.
# Each method is one such question; the check's verdict per method, then the answers at Int and at Union{Int,Missing}.
include("common.jl")
mod("P15 the package", quote
module See
using TraitWorld
@warn_not_fully_typed @trait_module
export q1, q2, q3, q4, q5, q6, q7, q8, q9, q10, q11, q12
function q1(v::Vector{T})::Bool where {T}; isconcretetype(T); end
function q2(v::Vector{T})::Bool where {T}; T isa Union; end
function q3(v::Vector{T})::Bool where {T}; Missing <: T; end
function q4(v::Vector{T})::Bool where {T}; T >: Missing; end
function q5(v::Vector{T})::Type where {T}; nonmissingtype(T); end
function q6(v::Vector{T})::Bool where {T}; isbitstype(T); end
function q7(v::Vector{T})::Vector{Union{T, Missing}} where {T}; Vector{Union{T, Missing}}(undef, length(v)); end
function q8(v::Vector{Union{T, Missing}})::Vector{T} where {T}; T[x for x in v if x !== missing]; end
function q9(v::Vector{T})::Int where {T}; n = 0; for x in v; x === missing && (n += 1); end; n; end
function q10(v::Vector{T})::Bool where {T}; T === Union{}; end
function q11(v::Vector{T}, w::Vector{S})::Bool where {T, S}; T === S; end
function q12(x::T)::Union{T, Missing} where {T}; x; end
end
end)
using .See
verdicts(See)
for (i, f) in enumerate((q1, q2, q3, q4, q5, q6, q9, q10))
    tr(() -> (f(Int[1]), f(Union{Int, Missing}[1, missing])), string("q", (1, 2, 3, 4, 5, 6, 9, 10)[i], " at Int | at Union{Int,Missing}"))
end
tr(() -> typeof(q7(Union{Int, Missing}[1])), "q7: Vector{Union{T,Missing}} at T = Union{Int,Missing}")
tr(() -> typeof(q8(Union{Int, Missing}[1, missing])), "q8(Vector{Union{Int,Missing}}): T is")
tr(() -> typeof(q8(Missing[missing])), "q8(Vector{Missing}): T is")
tr(() -> typeof(q8(Int[1])), "q8(Vector{Int})")
