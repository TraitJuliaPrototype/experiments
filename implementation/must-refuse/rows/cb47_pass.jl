# CB47 (chk1): a function handed to `sum` at an open value
(id = "CB47", way = "a function handed to `sum` at an open value", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB47
using TraitWorld
@enforce_fully_typed @trait_module
export g
function sq(x::F)::F where {F <: FloatLike}
    return x * x
end
function g(A::Vector{F})::F where {F <: FloatLike}
    return sum(sq, A)
end
end
""",
 check = (:holds, raw"""try N_CB47.g([1.0]); true catch; false end"""))
