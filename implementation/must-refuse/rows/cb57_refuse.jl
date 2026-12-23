# CB57 (chk1): a default body raises at one member, called at a box
(id = "CB57", way = "a default body raises at one member, called at a box", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB57
using TraitWorld
@enforce_fully_typed @trait_module
export g
@trait Vb begin
    vb(x::Vb)::Int = (x isa Int64 ? nosuch(x) : 1)
end
@implement Vb Int64 begin end
g(x::Dynamic{Vb})::Int = vb(x)
end
""",
 check = (:holds, raw"""try N_CB57.g(Dynamic{N_CB57.Vb}(1)); true catch; false end"""))
