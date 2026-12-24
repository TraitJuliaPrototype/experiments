# Gate (stage keep, E-984, finding 796; compiler §7.6; traits §14): a check that finds its program's code kept says what a check from nothing says:
# a program of a package, whose code an earlier session's check left; the calls that can only raise are inferred again at their constants from
# the records of kept code, and named with their lines and texts (finding 752).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n287_kept_says_the_same.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n287: kept, and says the same" begin
    write_checks()
    s = session(cases, "raising", "")
    @test startswith(s, "same refused loaded\n") && contains(s, "missing_field") && contains(s, "`positive(-1)` raises ErrorException") || (println(s); false)
end
println("n287_kept_says_the_same: OK")
