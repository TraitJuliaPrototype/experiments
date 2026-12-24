# CB90 (chk1): a default body returns no member of its declared trait
(id = "CB90", way = "a default body returns no member of its declared trait", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB90
using TraitWorld
@enforce_fully_typed @trait_module
export Vb, vb
@trait Vb begin
    vb(x::Vb)::Vb = nothing
end
@implement Vb String begin end
end
""",
 check = (:holds, raw"""try N_CB90.vb("a"); true catch; false end"""))
