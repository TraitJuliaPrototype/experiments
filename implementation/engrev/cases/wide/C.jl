module C
using TraitWorld, A, B
@enforce_fully_typed @trait_module
export report
function report(r::Reading)::String
    return holes([r, Reading(2.0)])
end
end
