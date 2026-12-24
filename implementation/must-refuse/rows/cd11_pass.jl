# CD11 (chk2): a closure given to another package's `Callable{Tuple{T}, T}` answers what it declares
(id = "CD11", way = "a closure given to another package's `Callable{Tuple{T}, T}` answers what it declares", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD11C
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
module N_CD11
using TraitWorld, ..N_CD11C
@enforce_fully_typed @trait_module
export g
g(x::Float64)::Float64 = ap(y -> 2 * y, x)
end
""",
 check = (:holds, raw"""try N_CD11.g(1.0) == 2.0 || error(); true catch; false end"""))
