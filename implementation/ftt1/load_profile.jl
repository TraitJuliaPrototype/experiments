# E-584's attribution: where `using TraitWorld` spends its time on the stage (a sampling profile, flat, by count)
using Profile
Profile.init(n = 10^7, delay = 0.001)
t = time()
@profile @eval using TraitWorld
println("using TraitWorld: ", round(time() - t, digits = 3), " s")
Profile.print(format = :flat, sortedby = :count, mincount = 15, C = true)
