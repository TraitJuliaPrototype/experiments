# prof.jl: where the check of the target program spends its time when what can be kept is kept (after another program's check)
include(joinpath(@__DIR__, "session.jl"))
using Profile
ask(M1); ask(M2)
println("again: ", ask(M1)[2], " ms"); ask(M2)
println("again: ", ask(M1)[2], " ms"); ask(M2)
Profile.init(n = 10^7, delay = 0.0005); Profile.clear()
@profile ask(M1)
Profile.print(IOContext(stdout, :displaysize => (100000, 260)); C = false, mincount = 40, maxdepth = 60, format = :tree)
