# CD14 (chk2): code given to a parameter of another package's function that states nothing, which raises
(id = "CD14", way = "code given to a parameter of another package's function that states nothing, which raises", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD14C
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
module N_CD14
using TraitWorld, ..N_CD14C
@enforce_fully_typed @trait_module
export g
tw(x::Int)::Int = nosuch(x)
g(x::Int)::Int = each(tw, x) + tw(x)
end
""",
 check = (:holds, raw"""try N_CD14.g(1); true catch; false end"""))
