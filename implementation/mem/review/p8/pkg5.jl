# the package's table, filled by the program while it is loaded
using TraitWorld, MP
MP.TABLE[:c] = Dog(0x01)
run_(n::Int) = both(MP.TABLE[n > 5 ? :a : :c])
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
