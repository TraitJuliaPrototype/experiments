# decl, criterion 5: `@info` and `readlines` in a checked package. logp.sh: its verdicts while it is precompiled, and the same bodies' in a session.
module LogP
using TraitWorld
@enforce_fully_typed @trait_module
export twice, lines
function twice(x::Int)::Int
    @info "doubling" x
    return 2x
end
lines(p::String)::Int = length(readlines(p))
end
