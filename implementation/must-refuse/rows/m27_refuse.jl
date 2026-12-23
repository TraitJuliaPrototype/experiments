# M27 (ne10, 483): a keyword at a trait bound
(id = "M27", way = "a keyword at a trait bound", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M27
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k::T = 1) where {T <: Base.Arithmetic} = k isa Int ? 1 : o(k)
end
""",
 check = (:holds, raw"""try N10_M27.e(1; k = 2.0); true catch; false end"""))
