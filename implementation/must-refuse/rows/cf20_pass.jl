# CF20 (chk4): a call given the wrapper of a value known by its trait
(id = "CF20", way = "a call given the wrapper of a value known by its trait", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF20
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
function take(c::Column, idx::Vector{Int})
v = Vector{eltype(c)}(undef, length(idx))
for k in eachindex(idx)
v[k] = cell(c, idx[k])
end
return v
end
export g
function g(cols::Vector{Column}, idx::Vector{Int})::Vector{Column}
out = Column[]
for c in cols
push!(out, take(compiled_for(c), idx))
end
return out
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF20, :(g(Column[[1, 2], [1.0, missing]], [2, 1]))); true; catch; false; end"""))
