# CF16 (chk4): `setindex!` at a `Dict` of a union
(id = "CF16", way = "`setindex!` at a `Dict` of a union", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF16
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(d::Dict{String, Union{T, Nothing}}, r::Union{T, Nothing})::Int where {T}
d["a"] = r
return length(d)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF16, :(g(Dict{String,Union{Int,Nothing}}(), nothing))); true; catch; false; end"""))
