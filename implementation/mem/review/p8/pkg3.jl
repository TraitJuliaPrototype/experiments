# what the package's `__init__` puts in a global
using TraitWorld, MP
run_(n::Int) = both(MP.registry[1])
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
