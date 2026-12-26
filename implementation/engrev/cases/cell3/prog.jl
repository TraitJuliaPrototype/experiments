using A
function (@main)(args::Vector{String})::Cint
    column = Union{Missing,Float64}[1.0, missing, 2.0]
    println(Core.stdout, length(tally(column)))
    return 0
end
