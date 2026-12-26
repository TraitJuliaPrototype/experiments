using C
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, go(2))
    return 0
end
