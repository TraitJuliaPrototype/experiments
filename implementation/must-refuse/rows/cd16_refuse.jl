# CD16 (chk2): the same, called at an argument it does not take
(id = "CD16", way = "the same, called at an argument it does not take", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD16
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(f::All{Function, Callable{Tuple{Int}, Float64}})::Float64 = f("a")
end
""",
 check = (:holds, raw"""try N_CD16.g(x -> 1.0 * x); true catch; false end"""))
