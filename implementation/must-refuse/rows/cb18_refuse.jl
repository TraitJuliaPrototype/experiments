# CB18 (chk1): a callee calls its `Callable` at another type
(id = "CB18", way = "a callee calls its `Callable` at another type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB18
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(f::Callable{Tuple{K}, Bool}, x::K)::Bool where {K}
    return f(1)
end
end
""",
 check = (:holds, raw"""try N_CB18.g(isempty, "a"); true catch; false end"""))
