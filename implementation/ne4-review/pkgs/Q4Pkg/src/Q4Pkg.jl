# The review of ne4: row RS5's package as a package of its own (an image). The present check accepts it (traits T-203),
# the bounds check refuses it.
module Q4Pkg
using TraitWorld
@enforce_fully_typed @trait_module
export rs5p
function rs5p(x::A, y::B)::Int where {A, B}
    if x isa B
        return "same type"
    end
    return 1
end
end
