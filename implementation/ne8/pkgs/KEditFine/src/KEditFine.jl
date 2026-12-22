# ne8: as KEdit, the later method one under which the entry still passes.
module KEditFine
module Inner
using TraitWorld
@warn_not_fully_typed @trait_module
export kind2
classify2(x) = 1
function kind2(x::T)::Int where {T}
    return classify2(x)
end
end
Inner.classify2(x::Int) = 2
end
