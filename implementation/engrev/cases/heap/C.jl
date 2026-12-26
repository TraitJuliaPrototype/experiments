module C
using TraitWorld, A
@enforce_fully_typed @trait_module
export go
function go(n::Int)::Int
    return sum(topk([3, 1, n], 2))
end
end
