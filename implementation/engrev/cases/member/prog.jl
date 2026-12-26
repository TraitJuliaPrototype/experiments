using C
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, first_id(3 + length(args)))
    return 0
end
