# P06: a where variable that stands for a value, not a type (N in NTuple{N,T}, Array{T,N}, Val{N}). The check reads an
# open variable at an opaque type. Julia's variables have no kinds.
include("common.jl")
mod("P06 the package", quote
module K
using TraitWorld
@warn_not_fully_typed @trait_module
export nd, tl, firstn, pv, vlen
function nd(a::Array{T, N})::Int where {T, N}; N; end
function tl(t::NTuple{N, Int})::Int where {N}; N + 1; end
function firstn(t::NTuple{N, Int})::Int where {N}; N > 0 ? t[1] : 0; end
function pv(::Val{T})::Int where {T}; length(Vector{T}()); end
function vlen(::Val{N})::Int where {N}; N::Int; end
end
end)
using .K
verdicts(K)
tr(() -> nd(zeros(2, 2)), "nd(Matrix)")
tr(() -> tl((1, 2)), "tl((1,2))")
tr(() -> pv(Val(Int)), "pv(Val(Int))")
tr(() -> pv(Val(1)), "pv(Val(1)): T bound to the value 1")
tr(() -> (Val{1} <: (Val{T} where {T <: Any}), Val{1} <: (Val{T} where {T <: Number})), "Val{1} <: Val{T}, Val{T<:Number}")
