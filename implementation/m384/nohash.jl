# Rm384: every instance without a hash.
include("layout.jl")
using Rm384
m = only(methods(Rm384.nohash)); s = m.specializations; n0 = count(!isnothing, s)
println("Rm384.nohash: ", join(x === nothing ? '.' : 'n' for x in s), ", ", Layout.faults(m))
for i in 1:40; Rm384.inst(Rm384.nohash, Val{i}); Rm384.inst(Rm384.nohash, Union{Val{i},Symbol}); end
n = count(!isnothing, m.specializations); f = Layout.faults(m); n == n0 + 80 || push!(f, "80 were made")
println("  +80: ", n, " instances, ", isempty(f) ? "right" : "WRONG: " * join(f, "; "))
