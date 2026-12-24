# CF11 (chk4): the same at a field that code can write
(id = "CF11", way = "the same at a field that code can write", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF11
using TraitWorld
@enforce_fully_typed @trait_module
export H
mutable struct H{T}; a::Union{T, Nothing}; b::T; end
@noinline cl!(h::H{T}) where {T} = (h.a = nothing; 1)
export g
function g(h::H{T})::T where {T <: FloatLike}
return h.a === nothing ? h.b : (cl!(h); h.a + h.b)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF11, :(g(H{Float64}(2.0, 1.0)))); true; catch; false; end"""))
