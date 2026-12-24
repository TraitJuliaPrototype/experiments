# CF12 (chk4): the same, the variable assigned between the read and the test
(id = "CF12", way = "the same, the variable assigned between the read and the test", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF12
using TraitWorld
@enforce_fully_typed @trait_module
export H
struct H{T}; a::Union{T, Nothing}; b::T; end
export g
function g(v::Vector{H{T}})::T where {T <: FloatLike}
h = v[1]
if h.a !== (h = v[2]; nothing)
return h.a + h.b
end
return h.b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF12, :(g([H{Float64}(1.0, 1.0), H{Float64}(nothing, 1.0)]))); true; catch; false; end"""))
