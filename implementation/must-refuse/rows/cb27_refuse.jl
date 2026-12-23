# CB27 (chk1): a method at a union of a variable's types: one member raises
(id = "CB27", way = "a method at a union of a variable's types: one member raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB27
using TraitWorld
@enforce_fully_typed @trait_module
export g
function a(x::T)::Int where {T}
    return 1
end
a(x::Union{Int, String})::Int = x isa Int ? 2 : nosuch(x)
function g(x::T)::Int where {T}
    return a(x)
end
end
""",
 check = (:holds, raw"""try N_CB27.g("a"); true catch; false end"""))
