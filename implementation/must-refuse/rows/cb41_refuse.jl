# CB41 (chk1): `@assume` at an argument of no known type
(id = "CB41", way = "`@assume` at an argument of no known type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB41P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB41
using TraitWorld, ..N_CB41P
@enforce_fully_typed @trait_module
export g
g(v::Vector{Any})::Int = @assume of(v[1])::Int
end
""",
 check = (:holds, raw"""try N_CB41.g(Any["a"]); true catch; false end"""))
