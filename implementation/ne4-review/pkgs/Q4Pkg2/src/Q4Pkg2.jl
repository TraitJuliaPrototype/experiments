# The review of ne4: row X16's package as a package of its own (an image), passing both checks; a later method of
# `helper` by another module changes what `pick16` returns (X16: reported to the module that answers for it).
module Q4Pkg2
using TraitWorld
@enforce_fully_typed @trait_module
export pick16, rest16
helper(x) = x
function pick16(x::T)::T where {T}
    return helper(x)
end
rest16(x::Int)::Int = x + 1
end
