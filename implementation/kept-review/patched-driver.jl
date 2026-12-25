# juliac's driver with rules of the review's in the compiler: PATCH=951, 955 or both
occursin("951", ENV["PATCH"]) && include(joinpath(@__DIR__, "fix951.jl"))
occursin("955", ENV["PATCH"]) && include(joinpath(@__DIR__, "fix955.jl"))
occursin("place", ENV["PATCH"]) && include(joinpath(@__DIR__, "fixplace.jl"))
include(ENV["RV_DRIVER"])
