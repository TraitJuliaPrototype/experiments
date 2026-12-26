using A
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, sum(squares([1, 2, 3 + length(args)])))
    return 0
end
