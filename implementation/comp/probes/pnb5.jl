# program of trim.sh for the case f5 of pass-not-build.jl
include(joinpath(@__DIR__, "..", "pass-not-build.jl"))
function (@main)(args::Vector{String})::Cint
    r = P.f5(1.0)
    print(Core.stdout, r, '\n')
    return 0
end
