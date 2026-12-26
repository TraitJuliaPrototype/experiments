module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export total
function total(n::Int)::Int
    return score(Tagged(n, 2.5), t -> t.a + 1, [Tagged(n, 0.5)])
end
end
