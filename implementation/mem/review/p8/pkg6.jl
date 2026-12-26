# a default of the package
using TraitWorld, MP
run_(n::Int) = loud(MP.defaults(n).best)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
