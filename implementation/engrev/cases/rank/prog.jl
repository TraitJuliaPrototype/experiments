using C, B
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, winner(Player("x", 1), Player("y", 2)))
    return 0
end
