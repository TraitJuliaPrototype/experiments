# CB91 (chk1): an entry returns no member of its declared trait
(id = "CB91", way = "an entry returns no member of its declared trait", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB91
using TraitWorld
@enforce_fully_typed @trait_module
export Vb, vb, g
@trait Vb begin
    vb(x::Vb)::Int = 1
end
@implement Vb Int64 begin end
g(x::Int)::Vb = nothing
end
""",
 check = (:holds, raw"""try N_CB91.g(1); true catch; false end"""))
