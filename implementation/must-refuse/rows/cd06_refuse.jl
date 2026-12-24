# CD6 (chk2): the receiver itself of two types, one no member
(id = "CD6", way = "the receiver itself of two types, one no member", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD6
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
function g(x::Union{T, Nothing})::Int where {T <: Tr}
    return op(x, 1)
end
end
""",
 check = (:holds, raw"""try N_CD6.g(nothing); true catch; false end"""))
