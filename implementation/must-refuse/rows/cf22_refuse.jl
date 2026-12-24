# CF22 (chk4): two such wrappers taken for one type
(id = "CF22", way = "two such wrappers taken for one type", finding = "chk4", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CF22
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
same(a::T, b::T) where {T} = 1
export g
function g(cols::Vector{Column})::Int
return same(compiled_for(cols[1]), compiled_for(cols[2]))
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF22, :(g(Column[[1, 2], [1.0, missing]]))); true; catch; false; end"""))
