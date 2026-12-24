# CE3 (chk3): the same, a pair whose element is another
(id = "CE3", way = "the same, a pair whose element is another", finding = "chk3", expect = :refuse,
 package = raw"""
module N_CE3
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.iterate(v::Vector{My})::Union{Nothing, Tuple{String, Int}} = ("a", 2)
function g(v::Vector{T})::T where {T}
    return (n = v[1]; for x in v; n = x; end; n)
end
end
""",
 check = (:holds, raw"""try N_CE3.g([N_CE3.My(1.0)]); true catch; false end"""))
