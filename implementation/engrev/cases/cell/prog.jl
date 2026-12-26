using C
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, kinds(Union{Missing,Float64}[1.0, missing, 2.0]))
    return 0
end
