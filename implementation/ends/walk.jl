# walk.jl: what the walks of a membership ask and replay, with JULIA_MEMBERSHIP_REPLAY_LOG=1 and the five ports loaded (logs/walk.log)
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
@trait MX; @trait MC; @trait MF; @implement MF Vector{T} where {T<:MC}
for i in 1:14; @eval struct $(Symbol(:S1_, i)) end; @eval struct $(Symbol(:S3_, i)) end; end
for i in 1:12; @eval @implement MX $(Symbol(:S1_, i)); @eval @implement MC $(Symbol(:S3_, i)); end
println(stderr, "MARK set"); @implement MX S1_13
println(stderr, "MARK fam"); @implement MC S3_13
println(stderr, "MARK end")
