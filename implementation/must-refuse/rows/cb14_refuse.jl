# CB14 (chk1): a function handed to an own `Callable` returns another type at one member
(id = "CB14", way = "a function handed to an own `Callable` returns another type at one member", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB14
using TraitWorld
@enforce_fully_typed @trait_module
export g
function ap(f::Callable{Tuple{K}, Bool}, x::K)::Bool where {K}
    return f(x)
end
yes(x::K) where {K} = true
yes(x::Int) = 1
function g(x::K)::Bool where {K}
    return ap(yes, x)
end
end
""",
 check = (:holds, raw"""try N_CB14.g(1); true catch; false end"""))
