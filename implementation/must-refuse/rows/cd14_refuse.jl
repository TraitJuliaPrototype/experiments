# CD14 (chk2): the same under an assumption: it says nothing of the code given
(id = "CD14", way = "the same under an assumption: it says nothing of the code given", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD14C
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
module N_CD14
using TraitWorld, ..N_CD14C
@enforce_fully_typed @trait_module
export g
first1(v::Vector{Int})::Int = v[1]
function g(v::Vector{T})::T where {T <: FloatLike}
    return @assume roll(first1, v)::T
end
end
""",
 check = (:holds, raw"""try N_CD14.g([1.0]); true catch; false end"""))
