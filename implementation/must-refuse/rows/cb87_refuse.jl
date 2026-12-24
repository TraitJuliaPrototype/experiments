# CB87 (chk1): a declared function of a package whose check failed, at an open type
(id = "CB87", way = "a declared function of a package whose check failed, at an open type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB87B
using TraitWorld
@warn_not_fully_typed @trait_module
export bad, good, Vb, vb
@trait Vb begin
    vb(x::Vb)::Int = nosuch(x)
end
@implement Vb Int64 begin end
function bad(x::K)::K where {K}
    return nosuch(x)
end
function good(x::K)::K where {K}
    return x
end
end
module N_CB87
using TraitWorld, ..N_CB87B
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return bad(x)
end
end
""",
 check = (:holds, raw"""try N_CB87.g(1); true catch; false end"""))
