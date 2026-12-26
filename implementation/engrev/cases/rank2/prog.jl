using A, B
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, best([Player("x", 1), Player("y", 2)], 1)[1].name)
    return 0
end
