# CF26 (chk4): a method that names one variable at two places, wrong there
(id = "CF26", way = "a method that names one variable at two places, wrong there", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF26
using TraitWorld
@enforce_fully_typed @trait_module
export Tag
struct Tag{T}; n::Int; end
same(x::Tag{T}, y::Tag{T}) where {T} = "a"
same(x::Tag{T}, y::Tag{S}) where {T, S} = true
export g
function g(x::Tag{T}, y::Tag{S})::Bool where {T, S}
return same(x, y)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF26, :(g(Tag{Int}(1), Tag{Int}(2)))); true; catch; false; end"""))
