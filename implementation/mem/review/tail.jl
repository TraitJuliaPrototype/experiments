function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args))::Int)
    return 0
end
