# CB22 (chk1): a variable whose bound names another: the tie is broken
(id = "CB22", way = "a variable whose bound names another: the tie is broken", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB22D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB22
using TraitWorld, ..N_CB22D
@enforce_fully_typed @trait_module
export g
function a(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}}
    return m
end
function g(x::Vector{T}, m::G)::G where {F <: FloatLike, G <: FloatLike, T <: Dt{F}}
    return a(x, m)
end
end
""",
 check = (:holds, raw"""try N_CB22.g([1], 1.0f0); true catch; false end"""))
