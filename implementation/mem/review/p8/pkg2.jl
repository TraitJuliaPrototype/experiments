# a value of the program through a package's code
using TraitWorld, MP
run_(n::Int) = both(MP.stored(Pet(UInt16(n)), n))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
