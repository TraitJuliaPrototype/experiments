# CB49 (chk1): a closure handed to another package's `Callable`
(id = "CB49", way = "a closure handed to another package's `Callable`", finding = "chk1", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CB49C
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
module N_CB49
using TraitWorld, ..N_CB49C
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return twice(y -> y, x)
end
end
""",
 check = (:holds, raw"""try N_CB49.g(1); true catch; false end"""))
