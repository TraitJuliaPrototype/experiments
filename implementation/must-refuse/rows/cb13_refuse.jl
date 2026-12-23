# CB13 (chk1): a method of another package's function added by a later package, for its own type
(id = "CB13", way = "a method of another package's function added by a later package, for its own type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB13
using TraitWorld
@enforce_fully_typed @trait_module
export g, p
@declare p(x::Any)::Bool
p(x::Any)::Bool = true
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 after = raw"""
module N_CB13L
using TraitWorld, ..N_CB13
@enforce_fully_typed @trait_module
struct My; x::Int; end
N_CB13.p(x::My) = 1
end
""",
 check = (:holds, raw"""try N_CB13.g([N_CB13L.My(1)]); true catch; false end"""))
