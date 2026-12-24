# CD7 (chk2): a keyword of two types handed on to one that takes one
(id = "CD7", way = "a keyword of two types handed on to one that takes one", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD7
using TraitWorld
@enforce_fully_typed @trait_module
export g
k(x::T; n::Int = 1) where {T} = n
function g(x::T, r::Union{Int, String})::Int where {T}
    return k(x; n = r)
end
end
""",
 check = (:holds, raw"""try N_CD7.g(1, "a"); true catch; false end"""))
