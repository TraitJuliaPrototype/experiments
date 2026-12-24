# CF17 (chk4): a keyword given a value that may be `nothing`
(id = "CF17", way = "a keyword given a value that may be `nothing`", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF17
using TraitWorld
@enforce_fully_typed @trait_module
k(x::T; n::Union{T, Nothing} = nothing) where {T <: FloatLike} = n === nothing ? x : x + n
export g
function g(x::T, r::Union{T, Nothing})::T where {T <: FloatLike}
return k(x; n = r)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF17, :(g(1.0, nothing))); Core.eval(N_CF17, :(g(1.0, 2.0))); true; catch; false; end"""))
