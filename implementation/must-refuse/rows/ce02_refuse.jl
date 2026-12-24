# CE2 (chk3): the same, no pair at some values only
(id = "CE2", way = "the same, no pair at some values only", finding = "chk3", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CE2
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.iterate(v::Vector{My})::Union{Nothing, String} = length(v) == 1 ? "a" : nothing
function g(v::Vector{T})::Int where {T}
    return (n = 0; for x in v; n += 1; end; n)
end
end
""",
 check = (:holds, raw"""try N_CE2.g([N_CE2.My(1.0)]); true catch; false end"""))
