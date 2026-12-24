# CD2 (chk2): the same at an open type, the argument `Any`
(id = "CD2", way = "the same at an open type, the argument `Any`", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD2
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
function g(x::T, r::Any)::Int where {T <: Tr}
    return op(x, r)
end
end
""",
 check = (:holds, raw"""try N_CD2.g(1, "a"); true catch; false end"""))
