# K30 (finding 480): K22 with the tuple a struct's field, its length in the parameter's bound
(id = "K30", way = "K22 with the tuple a struct's field, its length in the parameter's bound", finding = "ne9's review, 480", expect = :refuse,
 package = raw"""
module N9_K30
using TraitWorld
@enforce_fully_typed @trait_module
export k30
struct S{T}; t::T; end
export S
k30(x::S{T}) where {T<:Tuple{Vararg{Int}}} = length((1, x.t...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K30.k30(N9_K30.S((1, 2))); true catch e; !(e isa MethodError) end"))
