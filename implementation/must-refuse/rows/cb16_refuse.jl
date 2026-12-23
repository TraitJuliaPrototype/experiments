# CB16 (chk1): a closure handed to another package's `Callable` returns another type
(id = "CB16", way = "a closure handed to another package's `Callable` returns another type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB16C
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
module N_CB16
using TraitWorld, ..N_CB16C
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return twice(y -> 1, x)
end
end
""",
 check = (:holds, raw"""try N_CB16.g("a"); true catch; false end"""))
