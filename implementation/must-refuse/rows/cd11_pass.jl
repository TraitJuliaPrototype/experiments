# CD11 (chk2): the module's own function given to another package's undeclared function, under an assumption
(id = "CD11", way = "the module's own function given to another package's undeclared function, under an assumption", finding = "chk2", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CD11C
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
module N_CD11
using TraitWorld, ..N_CD11C
@enforce_fully_typed @trait_module
export g
function first1(v::Vector{T})::T where {T <: FloatLike}
    return v[1]
end
function g(v::Vector{T})::T where {T <: FloatLike}
    return @assume roll(first1, v)::T
end
end
""",
 check = (:holds, raw"""try N_CD11.g([1.0]) == 1.0 || error(); true catch; false end"""))
