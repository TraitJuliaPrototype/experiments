# CB63 (chk1): a default body raises at one member, called by nobody in its package
(id = "CB63", way = "a default body raises at one member, called by nobody in its package", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB63
using TraitWorld
@enforce_fully_typed @trait_module
export Vb, vb
@trait Vb begin
    vb(x::Vb)::Int = (x isa Int64 ? nosuch(x) : 1)
end
@implement Vb Int64 begin end
end
""",
 check = (:holds, raw"""try N_CB63.vb(1); true catch; false end"""))
