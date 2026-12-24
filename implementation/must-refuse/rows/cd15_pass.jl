# CD15 (chk2): a function known by `All{Function, Callable}` is called
(id = "CD15", way = "a function known by `All{Function, Callable}` is called", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD15
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(f::All{Function, Callable{Tuple{}, Float64}})::Float64 = f()
end
""",
 check = (:holds, raw"""try N_CD15.g(() -> 1.0) == 1.0 || error(); true catch; false end"""))
