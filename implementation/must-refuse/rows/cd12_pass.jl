# CD12 (chk2): the same at concrete types, nothing assumed
(id = "CD12", way = "the same at concrete types, nothing assumed", finding = "chk2", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CD12C
using TraitWorld
@enforce_fully_typed @trait_module
export ap, roll
function ap(f::Callable{Tuple{T}, T}, x::T)::T where {T}
    return f(x)
end
function roll(f::Callable{Tuple{Vector{T}}, R}, v::Vector{T}) where {T, R}
    return f(v)
end
end
module N_CD12
using TraitWorld, ..N_CD12C
@enforce_fully_typed @trait_module
export g
function first1(v::Vector{T})::T where {T <: FloatLike}
    return v[1]
end
g(v::Vector{Float64})::Float64 = roll(first1, v)
end
""",
 check = (:holds, raw"""try N_CD12.g([1.0]) == 1.0 || error(); true catch; false end"""))
