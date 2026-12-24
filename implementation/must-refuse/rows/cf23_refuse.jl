# CF23 (chk4): a method at one member's wrapper alone
(id = "CF23", way = "a method at one member's wrapper alone", finding = "chk4", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CF23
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
only(c::Compiled{Vector{Int}}) = 1
export g
function g(c::Column)::Int
return only(compiled_for(c))
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF23, :(g([1.0]))); true; catch; false; end"""))
