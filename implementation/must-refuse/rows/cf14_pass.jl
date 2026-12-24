# CF14 (chk4): a method that names one variable at two places
(id = "CF14", way = "a method that names one variable at two places", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF14
using TraitWorld
@enforce_fully_typed @trait_module
export Tag
struct Tag{T}; n::Int; end
same(x::Tag{T}, y::Tag{T}) where {T} = true
same(x::Tag{T}, y::Tag{S}) where {T, S} = false
export g
function g(x::Tag{T}, y::Tag{S})::Bool where {T, S}
return same(x, y)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF14, :(g(Tag{Int}(1), Tag{Int}(2)))); Core.eval(N_CF14, :(g(Tag{Int}(1), Tag{String}(2)))); true; catch; false; end"""))
