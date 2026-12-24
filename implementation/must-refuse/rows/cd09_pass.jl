# CD9 (chk2): an operation at an open type, the argument narrowed by `=== nothing`
(id = "CD9", way = "an operation at an open type, the argument narrowed by `=== nothing`", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD9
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
function g(x::T, r::Union{Int, Nothing})::Int where {T <: Tr}
    return r === nothing ? 0 : op(x, r)
end
end
""",
 check = (:holds, raw"""try N_CD9.g(1, nothing) == 0 || error(); true catch; false end"""))
