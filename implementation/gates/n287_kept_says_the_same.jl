# Gate (stage keep, E-984, finding 796; compiler §7.6; traits §14): a check that finds its program's code kept says what a check from nothing says:
# a program of a package, whose code an earlier session's check left; the calls that can only raise are inferred again at their constants from
# the records of kept code, and named with their lines and texts (finding 752).
# Where a recursion's types grow, code kept of its end, which another question asked, hides its beginning from no question (finding 860); and what hid it
# is kept no more, by whichever question makes it: no program's check pays for it twice.
# And the packages' own verdicts, kept in their images, are the same in whatever order the packages are asked in one world (finding 907).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n287_kept_says_the_same.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n287: kept, and says the same" begin
    write_checks()
    (v, s) = both(cases, "raising", "")
    @test v == "same refused refused loaded" && contains(s, "missing_field") && contains(s, "`positive(-1)` raises ErrorException") || (println(s); false)
    rm(keeps_checks; recursive = true)
    write_checks("hide")
    s = both(cases, "hidden", "")[1]
    @test s == "same refused accepted refused loaded; kept before: again3 again4 grow3 grow4; then: again4 grow4; then: again4 grow4" || (println(s); false)
    session(cases, "hide both", "")
    timedwait(() -> !any(startswith("writer.p"), readdir(keeps_checks)), 120)
    s = both(cases, "hidden", "")[1]
    @test startswith(s, "same refused accepted refused loaded;") && endswith(s, "then: again4 grow4") || (println(s); false)
    ne10 = joinpath(@__DIR__, "..", "ne10")
    s = session(joinpath(@__DIR__, "..", "kept", "asked.jl"); JULIA_LOAD_PATH = "@:$ne10/pkgs:$ne10/prefs-on:@stdlib")
    @test s == "the package true, its dependent meanwhile nothing, then true; checked again 0\n" || (println(s); false)
end
println("n287_kept_says_the_same: OK")
