module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export size_of_rule
function size_of_rule(c::Cond, strict::Bool)::Int
    return entries([c, Cond("x > 1")], strict)
end
end
