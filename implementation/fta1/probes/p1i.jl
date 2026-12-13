# Probe 1 as images: PB1's image makes the pair (Int, OldY) through its own subtrait. ARGS: default | strict (strict mode
# on before PB1 loads: the image hook refuses the membership where it would change code compiled by facts).
#   julia --project=<the library> p1i.jl default|strict
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using TraitWorld, Logging, Test
mode = ARGS[1]
@eval using PA1, PC1
println("  P1i $mode: before: caller(1) = ", Base.invokelatest(PC1.caller, 1))
mode == "strict" && TraitWorld.strict!(true)
lg = Test.TestLogger(min_level = Logging.Warn)
with_logger(lg) do
    @eval using PB1
end
for l in lg.logs; println("  log: ", first(replace(string(l.message), '\n' => ' '), 300)); end
a = Base.invokelatest(PC1.caller, 1); h = Base.invokelatest(() -> Int <: PA1.OldY)
println("P1i $mode: after: caller(1) = $a, Int <: OldY: $h (want ", mode == "strict" ? "0, false" : "set, true", ")")
