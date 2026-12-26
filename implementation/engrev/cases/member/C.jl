module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export first_id
function first_id(n::Int)::Int
    return box(Tagged(n, 2.5)).v.id
end
end
