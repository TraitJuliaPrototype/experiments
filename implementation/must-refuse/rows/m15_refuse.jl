# M15 (ne10, 489): a call of an opaque closure whose body the call does not know
(id = "M15", way = "a call of an opaque closure whose body the call does not know", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M15
using TraitWorld
@enforce_fully_typed @trait_module
export e
struct Bo; f::Core.OpaqueClosure{Tuple{Int},Int}; end
e(b::Bo)::Int = b.f(1)
end
""",
 check = (:holds, raw"""try N10_M15.e(N10_M15.Bo(Base.Experimental.@opaque Tuple{Int}->Int y -> push!(Int[], "x")[1])); true catch; false end"""))
