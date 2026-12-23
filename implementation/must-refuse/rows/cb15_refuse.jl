# CB15 (chk1): a function handed to another package's `Callable` has no method at its argument
(id = "CB15", way = "a function handed to another package's `Callable` has no method at its argument", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB15C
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
module N_CB15
using TraitWorld, ..N_CB15C
@enforce_fully_typed @trait_module
export g
h(x::Int)::Float64 = 1.0
g(x::Float64)::Float64 = solve(h, x)
end
""",
 check = (:holds, raw"""try N_CB15.g(1.0); true catch; false end"""))
