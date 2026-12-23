# CB26 (chk1): a variable whose bound names another: a member's own method raises
(id = "CB26", way = "a variable whose bound names another: a member's own method raises", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB26D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB26
using TraitWorld, ..N_CB26D
@enforce_fully_typed @trait_module
export g
function a(x::T)::Int where {F <: FloatLike, T <: Dt{F}}
    return 1
end
a(x::Int64)::Int = nosuch(x)
function g(x::T)::Int where {F <: FloatLike, T <: Dt{F}}
    return a(x)
end
end
""",
 check = (:holds, raw"""try N_CB26.g(1); true catch; false end"""))
