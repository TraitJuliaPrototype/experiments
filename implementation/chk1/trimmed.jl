# Gate n253's trimmed program: the shims of AShim, called by a fully typed package and at a member where the assumption is wrong
using TraitWorld, AShim, ACaller
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, "run ", ACaller.run(1), " both ", ACaller.both(1:3))
    println(Core.stdout, "lie ", AShim.lie([5, 6])[1])
    length(args) > 1 || return 0
    try
        println(Core.stdout, "travels on: ", length(AShim.lie(args)[1]))
    catch e
        e isa AssumptionError || rethrow()
        println(Core.stdout, "raises: ", e.site.text, " ", e.site.line)
        return 3
    end
    return 0
end
