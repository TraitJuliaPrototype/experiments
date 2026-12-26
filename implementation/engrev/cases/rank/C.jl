module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export winner
function winner(a::Player, b::Player)::String
    return best([a, b], 1)[1].name
end
end
