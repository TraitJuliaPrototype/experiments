module B
using TraitWorld
@enforce_fully_typed @trait_module
export Player
struct Player
    name::String
    points::Int
end
end
