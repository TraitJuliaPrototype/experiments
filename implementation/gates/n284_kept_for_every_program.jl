# Gate (stage keep, E-984, finding 796; compiler §7.6): what a check keeps for every program holds for every program. In one session: two programs
# that call one function of a package with other members, asked for by turns; and each edit of `../kept/cases.jl` between two checks. Each
# verdict against that of a process that keeps nothing. And a fault made, checked and repaired: the check accepts it again. And within one check: where a later round
# finds a member, no code that still holds rests on code that ended, also where the caller is only inlined (finding 871).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n284_kept_for_every_program.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n284: kept for every program" begin
    edits = ["a method", "a more specific method", "a method of Base", "a membership", "a member's method", "a member for another"]
    said = asyncmap(a -> both(cases, a...)[1], [("programs", ""); [("within", e) for e in edits]]; ntasks = 3)
    for (e, s) in zip(["programs"; edits], said)
        @test s == (e == "programs" ? "same accepted refused accepted" : "same refused") || (println(e, ": ", s); false)
    end
    s = both(cases, "repaired", "")[1]
    @test s == "same accepted" * " refused accepted"^3 || (println(s); false)
    s = session(cases, "rounds", "")
    @test s == join("$f: $v, a check's code there true, resting on ended code 0\n" for (f, v) in (("handed", "refused"), ("main", "accepted"), ("other", "refused"))) || (println(s); false)
end
println("n284_kept_for_every_program: OK")
