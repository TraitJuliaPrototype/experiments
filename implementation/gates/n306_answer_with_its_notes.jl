# Gate (stage keep, E-984, finding 951; compiler §7.6): who takes an answer of inference takes what it rests on. Two callers of one call at a constant, where the
# second takes the first's answer; the program is edited so that only the second is left. The kept answer is that of a process that keeps nothing: the
# second caller's code ends where the set has a new member (`members`), and a member that only an operation's result makes is still counted
# (`results`; the code of the call at its own types holds that note too, so this case holds also under BREAK=notes, `members` alone fails).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n306_answer_with_its_notes.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n306: an answer with its notes" begin
    for (c, s) in zip(("members", "results"), asyncmap(c -> both(cases, "notes", c)[1], ("members", "results")))
        @test s == "same accepted refused" || (println(c, ": ", s); false)
    end
end
println("n306_answer_with_its_notes: OK")
