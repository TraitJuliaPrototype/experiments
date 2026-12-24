# CB81 (chk1): `@assume` of a function: a value that holds each call to its signature
(id = "CB81", way = "`@assume` of a function: a value that holds each call to its signature", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB81F
export mk, mt, boom
mk(x) = y -> y
mt(x) = Base.inferencebarrier((y -> "a",))
boom(x) = error("a")
end
module N_CB81
using TraitWorld, ..N_CB81F
@enforce_fully_typed @trait_module
export g
g(x::Int)::Int = (@assume mk(x)::Callable{Tuple{Int}, Int})(x)
end
""",
 check = (:holds, raw"""try N_CB81.g(1) == 1 || error(); true catch; false end"""))
