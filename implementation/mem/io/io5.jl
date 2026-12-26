using TraitWorld
function (@main)(args::Vector{String})
    println(stdout, "ok ", length(args)); return 0
end
