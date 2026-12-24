# CE4 (chk3): the same, right
(id = "CE4", way = "the same, right", finding = "chk3", expect = :pass,
 package = raw"""
module N_CE4
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.iterate(v::Vector{My})::Union{Nothing, Tuple{My, Int}} = (v[1], 2)
function g(v::Vector{T})::T where {T}
    return (n = v[1]; for x in v; n = x; end; n)
end
end
""",
 check = (:holds, raw"""try N_CE4.g([N_CE4.My(1.0)]) isa N_CE4.My || error(); true catch; false end"""))
