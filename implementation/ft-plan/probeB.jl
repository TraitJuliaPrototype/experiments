# Probe B: the verifier's must-throw warnings on programs that build with 0 errors (rule 15's cost).
include(joinpath(@__DIR__, "common.jl"))
using TraitTables
using TraitTables.TableCore
base() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
mainA(args::Vector{String}) = (t = base(); length(TraitTables.summary_text(t)))
struct Cents <: Real; c::Int; end
mainJ(args::Vector{String}) = (t = base(); addcolumn!(t, "c", [Cents(1), Cents(2)]); length(TraitTables.summary_text(t)))
hello(args::Vector{String}) = (println(Core.stdout, "n = ", length(args)); 0)
rep("hello: println(Core.stdout, …)", hello, (Vector{String},); show_warns = 12)
rep("TraitTables A: the package's own column types", mainA, (Vector{String},); show_warns = 12)
rep("TraitTables J: a column of the program's own Real, no Float64 method", mainJ, (Vector{String},); show_warns = 12)
println("done")
