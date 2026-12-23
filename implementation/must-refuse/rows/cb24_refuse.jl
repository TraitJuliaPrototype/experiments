# CB24 (chk1): a variable whose bound names another: a test's branch returns another type
(id = "CB24", way = "a variable whose bound names another: a test's branch returns another type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB24D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB24
using TraitWorld, ..N_CB24D
@enforce_fully_typed @trait_module
export g
function g(x::T)::Int where {F <: FloatLike, T <: Dt{F}}
    return x isa Int64 ? "a" : 1
end
end
""",
 check = (:holds, raw"""try N_CB24.g(1); true catch; false end"""))
