# CB88 (chk1): an operation of a trait whose package's check failed, at its box
(id = "CB88", way = "an operation of a trait whose package's check failed, at its box", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB88B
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
module N_CB88
using TraitWorld, ..N_CB88B
@enforce_fully_typed @trait_module
export g
function g(x::T)::Int where {T <: Vb}
    return vb(x)
end
end
""",
 check = (:holds, raw"""try N_CB88.g(1); true catch; false end"""))
