# CB23 (chk1): a variable whose bound names another: a test's branch raises
(id = "CB23", way = "a variable whose bound names another: a test's branch raises", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB23D
using TraitWorld
@enforce_fully_typed @trait_module
export Dt, asf
@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end
@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end
@implement Dt{Float64} Float64 begin asf(x) = x end
@implement Dt{Float32} Float32 begin asf(x) = x end
end
module N_CB23
using TraitWorld, ..N_CB23D
@enforce_fully_typed @trait_module
export g
function g(x::T)::Int where {F <: FloatLike, T <: Dt{F}}
    return x isa Int64 ? nosuch(x) : 1
end
end
""",
 check = (:holds, raw"""try N_CB23.g(1); true catch; false end"""))
