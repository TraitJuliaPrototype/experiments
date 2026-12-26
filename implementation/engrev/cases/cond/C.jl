module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export size_of_rule
function size_of_rule(c::Cond)::Int
    return complete([c, Cond("x > 1")])
end
end
