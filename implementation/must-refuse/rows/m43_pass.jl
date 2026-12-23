# M43 (ne10): an `__init__` and a `@ccallable` method that are right
(id = "M43", way = "an `__init__` and a `@ccallable` method that are right", finding = "ne10", expect = :pass,
 package = raw"""
module N10_M43
using TraitWorld
@enforce_fully_typed @trait_module
export e
good(x::Int)::Int = x + 1
__init__() = (good(1); nothing)
Base.@ccallable ccg_M43(x::Int)::Int = good(x)
e(x::Int)::Int = x
end
""",
 check = (:holds, raw"""try N10_M43.ccg_M43(1); true catch; false end"""))
