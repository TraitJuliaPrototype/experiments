# program of trim.sh for the case f6 of pass-not-build.jl
include(joinpath(@__DIR__, "..", "pass-not-build.jl"))
function (@main)(args::Vector{String})::Cint
    r = P.f6(length(args))
    print(Core.stdout, r, '\n')
    return 0
end
