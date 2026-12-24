# CF10 (chk4): the same, the branches swapped
(id = "CF10", way = "the same, the branches swapped", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF10
using TraitWorld
@enforce_fully_typed @trait_module
export H
struct H{T}; a::Union{T, Nothing}; b::T; end
export g
function g(h::H{T})::T where {T <: FloatLike}
return h.a === nothing ? h.a + h.b : h.b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF10, :(g(H{Float64}(nothing, 1.0)))); Core.eval(N_CF10, :(g(H{Float64}(2.0, 1.0)))); true; catch; false; end"""))
