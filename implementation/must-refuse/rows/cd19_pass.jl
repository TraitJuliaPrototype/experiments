# CD19 (chk2): the owner's `zero` at its type
(id = "CD19", way = "the owner's `zero` at its type", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD19
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Nu; x::Float64; end
export Nu
Base.zero(::Type{Nu}) = Nu(0.0)
g(x::Int)::Nu = zero(Nu)
end
""",
 check = (:holds, raw"""try N_CD19.g(1) isa N_CD19.Nu || error(); true catch; false end"""))
