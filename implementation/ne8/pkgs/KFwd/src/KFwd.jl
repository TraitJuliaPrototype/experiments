# ne8: globals whose binding changed while the package was defined: exported and named before their definition, a struct
# with a constructor of its own (as TableCore's `Table`, `Column`, `colindex`).
module KFwd
using TraitWorld
@enforce_fully_typed @trait_module
export mk, idx, Box
mk(x::Int)::Box = Box(later(x))
struct Box
    w::Int
    x::Int
    Box(x::Int) = new(0, x)
end
@declare mk(x::Int)::Box        # (what `Box` is was not known where `mk` was written: rule 5 reads a result at the definition)
idx(b::Box)::Int = later(b.x)
later(x::Int)::Int = x
end
