# CF15 (chk4): the same where no other method takes the call
(id = "CF15", way = "the same where no other method takes the call", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF15
using TraitWorld
@enforce_fully_typed @trait_module
export Tag
struct Tag{T}; n::Int; end
same(x::Tag{T}, y::Tag{T}) where {T} = true
export g
function g(x::Tag{T}, y::Tag{S})::Bool where {T, S}
return same(x, y)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF15, :(g(Tag{Int}(1), Tag{Int}(2)))); Core.eval(N_CF15, :(g(Tag{Int}(1), Tag{String}(2)))); true; catch; false; end"""))
