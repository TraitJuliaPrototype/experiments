# E-562's follow-up: a sampling profile of a third `fully_typed` call at the ODE program's `main` (nothing changed).
app = abspath(ARGS[1]); include(app)
using Profile
const TW = TraitWorld
TW.fully_typed(Main.main, (Vector{String},)); TW.fully_typed(Main.main, (Vector{String},))
Profile.init(n = 10^7, delay = 0.001)
t0 = time_ns(); @profile TW.fully_typed(Main.main, (Vector{String},)); println("third call ", round((time_ns() - t0) / 1e6, digits = 1), " ms")
Profile.print(IOContext(stdout, :displaysize => (200, 240)); format = :flat, sortedby = :count, mincount = 40, noisefloor = 2)
