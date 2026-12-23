# CB62 (chk1): an own method of `isless` that states no type of its second argument raises, run by `minimum`
(id = "CB62", way = "an own method of `isless` that states no type of its second argument raises, run by `minimum`", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB62
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct My; x::Int; end
export My
Base.isless(a::My, b) = nosuch(a)
g(v::Vector{My})::My = minimum(v)
end
""",
 check = (:holds, raw"""try N_CB62.g([N_CB62.My(1), N_CB62.My(2)]); true catch; false end"""))
