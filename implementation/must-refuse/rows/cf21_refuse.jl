# CF21 (chk4): the same, wrong at a member
(id = "CF21", way = "the same, wrong at a member", finding = "chk4", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CF21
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
function total(c::Column)::Float64
s = 0.0
for i in 1:nrows(c)
s += cell(c, i)
end
return s
end
export g
function g(cols::Vector{Column})::Float64
s = 0.0
for c in cols
s += total(compiled_for(c))
end
return s
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF21, :(g(Column[["a"]]))); true; catch; false; end"""))
