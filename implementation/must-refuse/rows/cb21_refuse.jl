# CB21 (chk1): a member's method breaks its contract, called at a box
(id = "CB21", way = "a member's method breaks its contract, called at a box", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB21
using TraitWorld
@enforce_fully_typed @trait_module
export g
@trait Vb begin
    vb(x::Vb)::Int
end
@implement Vb Int64 begin vb(x) = 1 end
@implement Vb Float64 begin vb(x) = nosuch(x) end
g(x::Dynamic{Vb})::Int = vb(x)
end
""",
 check = (:holds, raw"""try N_CB21.g(Dynamic{N_CB21.Vb}(1.0)); true catch; false end"""))
