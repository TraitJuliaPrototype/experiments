# chk1, gate n252: functions handed to Julia's code at an open value, and its code read there
module BGive
using TraitWorld
@enforce_fully_typed @trait_module
export good, some, walk, first_of, there
@declare good(x::Any)::Bool
good(x::Any)::Bool = true
function some(A::Vector{K})::Bool where {K}
    return any(good, A)
end
function walk(v::Vector{K})::Int where {K}
    n = 0
    y = iterate(v)
    while y !== nothing
        n += 1
        y = iterate(v, y[2])
    end
    return n
end
(there(v::Vector{K})::Bool) where {K} = isassigned(v, 1)
function first_of(p::Pair{K, V})::K where {K, V}
    (a, b) = p
    return a
end
end
