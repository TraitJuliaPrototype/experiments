using C, B
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, report(Reading(1.0)))
    return 0
end
