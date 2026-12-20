# V4 (the review of ne6, 2026-12-20): `Core.finalizer` reached through a wrapper of the module's own; the finalizer's body
# a call no method takes
(id = "V4", way = "Core.finalizer through an own wrapper, the finalizer a call no method takes", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P4
using TraitWorld
@enforce_fully_typed @trait_module
export v4
mutable struct Cell4
    n::Int
end
fin4(c::Cell4) = (c.n + "one"; nothing)
reg4(f::F, c::Cell4) where {F} = (Core.finalizer(f, c); nothing)
function v4(x::Int)::Int
    c = Cell4(x)
    reg4(fin4, c)
    return c.n
end
end
""",
 program = raw"""
module R6_ProgV4; using ..R6_P4; main(args::Vector{String}) = v4(length(args)); end
""",
 check = (:holds, "try R6_P4.fin4(R6_P4.Cell4(1)); true catch; false end"))
