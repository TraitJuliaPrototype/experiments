# CB50 (chk1): a default body that calls the trait's operation
(id = "CB50", way = "a default body that calls the trait's operation", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB50
using TraitWorld
@enforce_fully_typed @trait_module
export g
@trait Vb begin
    vb(x::Vb)::Int
    two(x::Vb)::Int = vb(x) + vb(x)
end
@implement Vb Int begin vb(x) = 1 end
g(x::Dynamic{Vb})::Int = two(x)
end
""",
 check = (:holds, raw"""try N_CB50.g(Dynamic{N_CB50.Vb}(1)); true catch; false end"""))
