# CF24 (chk4): two values of type `Any` taken for one type
(id = "CF24", way = "two values of type `Any` taken for one type", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF24
using TraitWorld
@enforce_fully_typed @trait_module
@trait Column{T} begin
T = eltype(Self)
nrows(c::Column{T})::Int
cell(c::Column{T}, i::Int)::T
end
@implement Column{T} Vector{T} where {T} begin
nrows(c) = length(c)
cell(c, i) = c[i]
end
id(a) = a
same(a::T, b::T) where {T} = 1
struct Any2; v::Vector{Any}; end
export g
function g(h::Any2)::Int
return same(id(h.v[1]), id(h.v[2]))
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF24, :(g(Any2(Any[1, 2.0])))); true; catch; false; end"""))
