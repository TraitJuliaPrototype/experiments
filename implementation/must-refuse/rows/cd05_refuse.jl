# CD5 (chk2): another package's operation at a box, the argument of two types
(id = "CD5", way = "another package's operation at a box, the argument of two types", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD5T
using TraitWorld
@enforce_fully_typed @trait_module
export Tr, op, f2, f3
@trait Tr begin
    op(x::Tr, n::Int)::Int
end
@implement Tr Int64 begin
    op(x, n) = n
end
@implement Tr String begin
    op(x, n) = n
end
f2(x::Tr, n::Int)::Int = n
f3(x::Tr, n::Int)::Int = n
f3(x::Tr, n::String)::Int = 2
end
module N_CD5
using TraitWorld, ..N_CD5T
@enforce_fully_typed @trait_module
export g
g(x::Dynamic{Tr}, r::Union{Int, String})::Int = op(x, r)
end
""",
 check = (:holds, raw"""try N_CD5.g(Dynamic{N_CD5T.Tr}(1), "a"); true catch; false end"""))
