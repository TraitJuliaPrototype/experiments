# CF8 (chk4): `findfirst(isequal(x), v)`
(id = "CF8", way = "`findfirst(isequal(x), v)`", finding = "chk4", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CF8
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{T}, x::T)::Int where {T}
i = findfirst(isequal(x), v)
return i === nothing ? 0 : i
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF8, :(g([1,2], 2))); Core.eval(N_CF8, :(g([1], 3))); true; catch; false; end"""))
