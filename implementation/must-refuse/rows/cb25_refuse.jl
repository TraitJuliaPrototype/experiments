# CB25 (chk1): a variable whose bound names another: an assertion's result
(id = "CB25", way = "a variable whose bound names another: an assertion's result", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB25D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB25
using TraitWorld, ..N_CB25D
@enforce_fully_typed @trait_module
export g
function g(x::T)::String where {F <: FloatLike, T <: Dt{F}}
    return (y = x::Int64; y)
end
end
""",
 check = (:holds, raw"""try N_CB25.g(1); true catch; false end"""))
