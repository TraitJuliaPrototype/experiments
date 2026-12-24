# CE1 (chk3): `iterate` at `Vector{My}`, a member by Julia's family, returns no pair
(id = "CE1", way = "`iterate` at `Vector{My}`, a member by Julia's family, returns no pair", finding = "chk3", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CE1
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.iterate(v::Vector{My})::String = "a"
function g(v::Vector{T})::Int where {T}
    return (n = 0; for x in v; n += 1; end; n)
end
end
""",
 check = (:holds, raw"""try N_CE1.g([N_CE1.My(1.0)]); true catch; false end"""))
