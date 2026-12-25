# Gate (stage keep, E-984, finding 950; compiler §7.6; traits §14): a check of a program whose recursion grows its types ends, and says what a check from
# nothing says. The walk over the reached code infers again only what a check from nothing gave code: an instance whose answer the code took, and that no
# recursion limited.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n305_reached_code_ends.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n305: the reached code ends" begin
    for (c, s) in zip(("one", "two", "three", "four"), asyncmap(c -> both(cases, "walk", c)[1], ("one", "two", "three", "four"); ntasks = 2))
        @test s == "same refused" || (println(c, ": ", s); false)
    end
end
println("n305_reached_code_ends: OK")
