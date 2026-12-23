# M10 (ne10, 489): `invoke_in_world`
(id = "M10", way = "`invoke_in_world`", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M10
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
e(x::Int)::Int = (Base.invoke_in_world(Base.get_world_counter(), bad, x); 0)
end
""",
 check = (:holds, raw"""try N10_M10.e(1); true catch; false end"""))
