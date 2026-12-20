# The review of ne5 (question 6): row Q7's package as a package of its own (an image). The bounds engine refuses it only
# as "not yet" (the module's own function given to Julia's `foreach` at an open value); a precompile must not write
# an image of it, and nothing must load it.
module R5NYPkg
using TraitWorld
@enforce_fully_typed @trait_module
export q7p
hc7(y::Integer) = 2
function q7p(x::T)::Int where {T}
    foreach(hc7, (x,))
    return 1
end
end
