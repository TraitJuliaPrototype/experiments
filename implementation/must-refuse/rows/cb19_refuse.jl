# CB19 (chk1): a callee calls its `Callable` at a wider type
(id = "CB19", way = "a callee calls its `Callable` at a wider type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB19
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(f::Callable{Tuple{Int}, Bool}, x::Union{Int, String})::Bool = f(x)
end
""",
 check = (:holds, raw"""try N_CB19.g(iseven, "a"); true catch; false end"""))
