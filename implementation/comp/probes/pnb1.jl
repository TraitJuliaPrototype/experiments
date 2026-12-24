# program of trim.sh for the case f1 of pass-not-build.jl
include(joinpath(@__DIR__, "..", "pass-not-build.jl"))
function (@main)(args::Vector{String})::Cint
    r = P.f1(() -> 1.0, [2.0])[2]
    print(Core.stdout, r, '\n')
    return 0
end
