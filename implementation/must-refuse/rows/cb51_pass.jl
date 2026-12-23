# CB51 (chk1): a variable whose bound names another, passed on
(id = "CB51", way = "a variable whose bound names another, passed on", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB51D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB51
using TraitWorld, ..N_CB51D
@enforce_fully_typed @trait_module
export g
function a(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}}
    return m
end
function g(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}}
    return a(x, m)
end
end
""",
 check = (:holds, raw"""try N_CB51.g([1], 1.0); true catch; false end"""))
