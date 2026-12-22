# ne8: a package in warn mode whose submodule passes at its end; a method the package defines after it breaks the
# submodule's entry (the edit path while the image is written).
module KEdit
module Inner
using TraitWorld
@warn_not_fully_typed @trait_module
export kind2
classify2(x) = 1
function kind2(x::T)::Int where {T}
    return classify2(x)
end
end
Inner.classify2(x::Int) = "an int"
end
