# CD1 (chk2): an operation of the module's own trait at a box, its other argument of two types, one not declared
(id = "CD1", way = "an operation of the module's own trait at a box, its other argument of two types, one not declared", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD1
using TraitWorld
@enforce_fully_typed @trait_module
export Tr, op, g
@trait Tr begin
    op(x::Tr, n::Int)::Int
end
@implement Tr Int64 begin
    op(x, n) = n
end
@implement Tr String begin
    op(x, n) = n
end
g(x::Dynamic{Tr}, r::Union{Int, String})::Int = op(x, r)
end
""",
 check = (:holds, raw"""try N_CD1.g(Dynamic{N_CD1.Tr}(1), "a"); true catch; false end"""))
