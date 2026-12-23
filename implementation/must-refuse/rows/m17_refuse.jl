# M17 (ne10): a `@ccallable` method
(id = "M17", way = "a `@ccallable` method", finding = "ne10", expect = :refuse, deviation = "T-246",
 package = raw"""
module N10_M17
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
Base.@ccallable ccf_M17(x::Int)::Int = bad(x)
e(x::Int)::Int = x
end
""",
 check = (:holds, raw"""try N10_M17.ccf_M17(1); true catch; false end"""))
