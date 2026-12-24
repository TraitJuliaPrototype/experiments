# CB89 (chk1): a default body returns another type than `Self`
(id = "CB89", way = "a default body returns another type than `Self`", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB89
using TraitWorld
@enforce_fully_typed @trait_module
export Vb, vb
@trait Vb begin
    vb(x::Self)::Self = 1
end
@implement Vb String begin end
@implement Vb Int64 begin end
end
""",
 check = (:holds, raw"""try N_CB89.vb("a") isa String || error(); true catch; false end"""))
