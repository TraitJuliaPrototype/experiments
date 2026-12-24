# CD8 (chk2): an operation at a box, the argument narrowed by `isa`
(id = "CD8", way = "an operation at a box, the argument narrowed by `isa`", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD8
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
g(x::Dynamic{Tr}, r::Union{Int, String})::Int = r isa Int ? op(x, r) : 0
end
""",
 check = (:holds, raw"""try N_CD8.g(Dynamic{N_CD8.Tr}(1), "a") == 0 || error(); true catch; false end"""))
