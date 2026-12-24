# CD20 (chk2): the type itself given to Julia's code to keep
(id = "CD20", way = "the type itself given to Julia's code to keep", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD20
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Nu; x::Float64; end
export Nu
const KP = Ref{Any}(nothing)
g(x::Int)::Nu = (KP[] = Nu; KP[](x)::Nu)
end
""",
 check = (:holds, raw"""try N_CD20.g(1) isa Int || error(); true catch; false end"""))
