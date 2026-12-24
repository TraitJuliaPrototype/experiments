# CD12 (chk2): the same at an open type, the module's own function
(id = "CD12", way = "the same at an open type, the module's own function", finding = "chk2", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CD12C
using TraitWorld
@enforce_fully_typed @trait_module
export ap, each
function ap(f::Callable{Tuple{T}, T}, x::T)::T where {T}
    return f(x)
end
function each(f, x::Int)::Int
    return x
end
end
module N_CD12
using TraitWorld, ..N_CD12C
@enforce_fully_typed @trait_module
export g
tw(x::T) where {T <: FloatLike} = x + x
function g(x::T)::T where {T <: FloatLike}
    return ap(tw, x)
end
end
""",
 check = (:holds, raw"""try N_CD12.g(1.0) == 2.0 || error(); true catch; false end"""))
