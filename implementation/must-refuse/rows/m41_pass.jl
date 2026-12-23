# M41 (ne10, 483): a keyword of a union type, asked first
(id = "M41", way = "a keyword of a union type, asked first", finding = "ne10, 483", expect = :pass, deviation = "T-247",
 package = raw"""
module N10_M41
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k::Union{Nothing,String} = nothing)::Int = k === nothing ? 0 : o(k)
end
""",
 check = (:holds, raw"""try N10_M41.e(1; k = "a"); true catch; false end"""))
