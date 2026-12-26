# a global of the package assigned by the program
using TraitWorld, MP
run_(n::Int) = (setglobal!(MP, :current, Cat(UInt8(n), 1.0)); both(MP.current))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
