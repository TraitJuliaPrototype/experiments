# CD24 (chk2): an operation of one type at a value of one trait and a box of another
(id = "CD24", way = "an operation of one type at a value of one trait and a box of another", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD24
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(x::Bounded, a::Dynamic{All{IntegerLike, Bounded}}) = typemax(x) - a
end
""",
 check = (:holds, raw"""try N_CD24.g(Int8(1), Dynamic{All{IntegerLike, Bounded}}(2)); true catch; false end"""))
