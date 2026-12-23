# CB17 (chk1): a closure handed to another package's `Callable` raises
(id = "CB17", way = "a closure handed to another package's `Callable` raises", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB17C
using TraitWorld
@enforce_fully_typed @trait_module
export solve, twice
function solve(f::Callable{Tuple{Float64}, Float64}, x::Float64)::Float64
    return f(x)
end
function twice(f::Callable{Tuple{T}, T}, x::T)::T where {T}
    return f(f(x))
end
end
module N_CB17
using TraitWorld, ..N_CB17C
@enforce_fully_typed @trait_module
export g
g(x::Float64)::Float64 = solve(y -> nosuch(y), x)
end
""",
 check = (:holds, raw"""try N_CB17.g(1.0); true catch; false end"""))
