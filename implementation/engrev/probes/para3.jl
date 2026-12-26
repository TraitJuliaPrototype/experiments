# seed 34004 of gen.jl, by hand: the closed check before the run, after it, and `fully_typed`
include("lib.jl")
const T0 = read(joinpath(@__DIR__, "../logs/seed-34004-on.log"), String)
A = split(split(T0, "# A\n")[2], "# B\n")[1]; B = split(split(T0, "# B\n")[2], "# calls\n")[1]
mod("A34004", String(A)); mod("B34004", "using ..A34004\nimport ..A34004: op1, op2, op3\n" * B); Core.eval(Main, :(using Main.A34004, Main.B34004))
ENV["X"] = "1"
c = "A34004.g1(B34004.P1(1, 2.5), nothing, (z -> 1), B34004.P1{Float64}[B34004.P1(1, 2.5), B34004.P1(7, 0.5)])"
typed(c); run(c); typed(c)
c2 = "A34004.g1(B34004.P1(1, 2.5), nothing, (z -> 1), [B34004.P1(1, 2.5)])"; typed(c2)
println("--- fresh modules, the run first")
mod("A1", String(A)); mod("B1", "using ..A1\nimport ..A1: op1, op2, op3\n" * B)
c = "A1.g1(B1.P1(1, 2.5), nothing, (z -> 1), B1.P1{Float64}[B1.P1(1, 2.5), B1.P1(7, 0.5)])"; run(c); typed(c)
