# CF9 (chk4): a test of a field that no code can write says what the next read gives
(id = "CF9", way = "a test of a field that no code can write says what the next read gives", finding = "chk4", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CF9
using TraitWorld
@enforce_fully_typed @trait_module
export H
struct H{T}; a::Union{T, Nothing}; b::T; end
export g
function g(h::H{T})::T where {T <: FloatLike}
return h.a === nothing ? h.b : h.a + h.b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF9, :(g(H{Float64}(nothing, 1.0)))); Core.eval(N_CF9, :(g(H{Float64}(2.0, 1.0)))); true; catch; false; end"""))
