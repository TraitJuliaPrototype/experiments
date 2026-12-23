# CB20 (chk1): a default body raises at one member
(id = "CB20", way = "a default body raises at one member", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB20
using TraitWorld
@enforce_fully_typed @trait_module
export g
@trait Vb begin
    vb(x::Vb)::Int = (x isa Int64 ? nosuch(x) : 1)
end
@implement Vb Int64 begin end
g(x::Vb)::Int = vb(x)
end
""",
 check = (:holds, raw"""try N_CB20.g(1); true catch; false end"""))
