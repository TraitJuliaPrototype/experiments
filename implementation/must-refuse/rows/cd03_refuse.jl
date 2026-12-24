# CD3 (chk2): the same, the argument an element that may be `nothing`
(id = "CD3", way = "the same, the argument an element that may be `nothing`", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD3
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
g(x::Dynamic{Tr}, r::Vector{Union{Int, Nothing}})::Int = op(x, r[1])
end
""",
 check = (:holds, raw"""try N_CD3.g(Dynamic{N_CD3.Tr}(1), Union{Int, Nothing}[nothing]); true catch; false end"""))
