# CB92 (chk1): a default body returns `Self`, an entry a member of its declared trait
(id = "CB92", way = "a default body returns `Self`, an entry a member of its declared trait", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB92
using TraitWorld
@enforce_fully_typed @trait_module
export Vb, vb, g
@trait Vb begin
    vb(x::Self)::Self = x
end
@implement Vb Int64 begin end
g(x::Int)::Vb = vb(x)
end
""",
 check = (:holds, raw"""try N_CB92.g(1); true catch; false end"""))
