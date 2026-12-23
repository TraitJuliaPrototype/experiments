# chk1, gate n252: a checked package on top
module BUse
using TraitWorld, BGive
@enforce_fully_typed @trait_module
export use
function use(A::Vector{K}, p::Pair{K, Int})::Int where {K}
    return some(A) ? walk(A) : 0
end
end
