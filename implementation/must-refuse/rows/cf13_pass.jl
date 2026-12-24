# CF13 (chk4): the same by `isnothing`
(id = "CF13", way = "the same by `isnothing`", finding = "chk4", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CF13
using TraitWorld
@enforce_fully_typed @trait_module
export H
struct H{T}; a::Union{T, Nothing}; b::T; end
export g
function g(h::H{T})::T where {T <: FloatLike}
return isnothing(h.a) ? h.b : h.a + h.b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF13, :(g(H{Float64}(nothing, 1.0)))); Core.eval(N_CF13, :(g(H{Float64}(2.0, 1.0)))); true; catch; false; end"""))
