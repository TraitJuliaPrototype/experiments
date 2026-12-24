# CB80 (chk1): `@assume` of a function inside the result
(id = "CB80", way = "`@assume` of a function inside the result", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB80F
export mk, mt, boom
mk(x) = y -> y
mt(x) = Base.inferencebarrier((y -> "a",))
boom(x) = error("a")
end
module N_CB80
using TraitWorld, ..N_CB80F
@enforce_fully_typed @trait_module
export g
g(x::Int)::Int = (@assume mt(x)::Tuple{Callable{Tuple{Int}, Int}})[1](x)
end
""",
 check = (:holds, raw"""try N_CB80.g(1); true catch; false end"""))
