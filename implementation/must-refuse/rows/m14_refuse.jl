# M14 (ne10, 489): a call of a field typed `Function`, of an argument
(id = "M14", way = "a call of a field typed `Function`, of an argument", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M14
using TraitWorld
@enforce_fully_typed @trait_module
export e
struct Bx; f::Function; end
mk() = Bx(b -> push!(Int[], "x"))
export mk
e(b::Bx)::Int = (b.f(1); 0)
end
""",
 check = (:holds, raw"""try N10_M14.e(N10_M14.mk()); true catch; false end"""))
