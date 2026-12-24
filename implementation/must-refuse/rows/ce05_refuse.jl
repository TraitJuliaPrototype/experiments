# CE5 (chk3): `length` at `Vector{My}` with another result
(id = "CE5", way = "`length` at `Vector{My}` with another result", finding = "chk3", expect = :refuse,
 package = raw"""
module N_CE5
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.length(v::Vector{My})::String = "a"
function g(v::Vector{T})::Int where {T}
    return length(v)
end
end
""",
 check = (:holds, raw"""try N_CE5.g([N_CE5.My(1.0)]); true catch; false end"""))
