# CB79 (chk1): `@assume` inside a generated function
(id = "CB79", way = "`@assume` inside a generated function", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB79F
export mk, mt, boom
mk(x) = y -> y
mt(x) = Base.inferencebarrier((y -> "a",))
boom(x) = error("a")
end
module N_CB79
using TraitWorld, ..N_CB79F
@enforce_fully_typed @trait_module
export g
@generated function g(x::Int)::Int
    return :(@assume mt(x)::Int)
end
end
""",
 check = (:holds, raw"""try N_CB79.g(1); true catch; false end"""))
