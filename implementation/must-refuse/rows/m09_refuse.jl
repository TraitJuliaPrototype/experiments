# M9 (ne10, 489): `@invokelatest`: Julia types it `Any`, and it raises in strict mode
(id = "M9", way = "`@invokelatest`: Julia types it `Any`, and it raises in strict mode", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M9
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
e(x::Int)::Int = (Base.@invokelatest bad(x); 0)
end
""",
 check = (:holds, raw"""try N10_M9.e(1); true catch; false end"""))
