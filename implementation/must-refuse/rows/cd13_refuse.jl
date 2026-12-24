# CD13 (chk2): a function given to another package's `Callable` has no method at the stated argument
(id = "CD13", way = "a function given to another package's `Callable` has no method at the stated argument", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD13C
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
module N_CD13
using TraitWorld, ..N_CD13C
@enforce_fully_typed @trait_module
export g
tw(x::Int)::Int = x
g(x::Float64) = ap(tw, x)
end
""",
 check = (:holds, raw"""try N_CD13.g(1.0); true catch; false end"""))
