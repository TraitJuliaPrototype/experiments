# firstprof.jl: where a new session's first check of the target program spends its time (with what earlier sessions' checks left, where the store holds it)
include(joinpath(@__DIR__, "session.jl"))
using Profile
Profile.init(n = 10^7, delay = 0.0005); Profile.clear()
@profile ask(1 < 0 ? M2 : M1)
get(ENV, "FLAT", "") == "1" ? Profile.print(IOContext(stdout, :displaysize => (100000, 230)); C = true, mincount = parse(Int, get(ENV, "MIN", "40")), format = :flat, sortedby = :count, noisefloor = 0) :
Profile.print(IOContext(stdout, :displaysize => (100000, 230)); C = get(ENV, "C", "") == "1", mincount = parse(Int, get(ENV, "MIN", "40")), maxdepth = parse(Int, get(ENV, "DEPTH", "45")), format = :tree)
