# Gate (stage keep, E-984, finding 796; compiler §7.6): what a check keeps for every program holds for every program. In one session: two programs
# that call one function of a package with other members, asked for by turns; and each edit of `../kept/cases.jl` between two checks. Each
# verdict against a check with nothing kept. And a fault made, checked and repaired: the check accepts it again. And within one check: where a later round
# finds a member, no code that still holds rests on code that ended, also where the caller is only inlined (finding 871).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n284_kept_for_every_program.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n284: kept for every program" begin
    edits = ["a method", "a more specific method", "a method of Base", "a membership", "a member's method", "a member for another"]
    said = asyncmap(a -> session(cases, a...), [("programs", ""); [("within", e) for e in edits]]; ntasks = 3)
    for (e, s) in zip(["programs"; edits], said)
        @test s == (e == "programs" ? "same Bool[1, 0, 1]\n" : "same refused loaded\n") || (println(e, ": ", s); false)
    end
    s = session(cases, "repaired", "")
    @test s == "at first true\n" * join("$w: refused, repaired: accepted\n" for w in ("a method", "a loop's method", "a member for another")) * "the last as from nothing: true\n" || (println(s); false)
    s = session(cases, "rounds", "")
    @test s == join("$f: $v, a check's code there true, resting on ended code 0\n" for (f, v) in (("handed", "refused"), ("main", "accepted"), ("other", "refused"))) || (println(s); false)
end
println("n284_kept_for_every_program: OK")
