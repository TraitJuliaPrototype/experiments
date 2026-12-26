# P16: a variable bounded by a closed abstract type that is no trait (Number, Real), and promotion against Self.
include("common.jl")
mod("P16 the package", quote
module Nb
using TraitWorld
@warn_not_fully_typed @trait_module
export addn, ltn, half, twice, inc, incf, mean2, lit, mixed, cmp0
function addn(x::T, y::T)::T where {T <: Number}; x + y; end
function ltn(x::T, y::T)::Bool where {T <: Real}; x < y; end
function half(x::T)::T where {T <: FloatLike}; 0.5 * x; end
function twice(x::T)::T where {T <: FloatLike}; 2x; end
function inc(x::T)::T where {T <: IntegerLike}; x + 1; end
function incf(x::T)::T where {T <: FloatLike}; x + 1; end
function mean2(x::T, y::T)::T where {T <: FloatLike}; (x + y) / 2; end
function lit(x::T)::T where {T <: FloatLike}; x + one(x); end
function mixed(x::T, y::S)::T where {T <: Arithmetic, S <: Arithmetic}; x + y; end
function cmp0(x::T)::Bool where {T <: IntegerLike}; x == 0; end
end
end)
using .Nb
verdicts(Nb)
tr(() -> (inc(Int8(1)), typeof(Int8(1) + 1)), "inc(Int8(1)); typeof(Int8(1)+1)")
