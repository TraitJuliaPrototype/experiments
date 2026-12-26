module C
using TraitWorld, A
@enforce_fully_typed @trait_module
export go
function go(n::Int)::Float64
    return mean_([1.0, 2.0]) + dot_([1.0, 2.0], [3.0, 4.0])
end
end
