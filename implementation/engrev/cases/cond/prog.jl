using C, B
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, size_of_rule(Cond("y < 2")))
    return 0
end
