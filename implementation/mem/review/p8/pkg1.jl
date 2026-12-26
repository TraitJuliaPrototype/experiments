# values that a package's image holds
using TraitWorld, MP
run_(n::Int) = MP.warm()
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
