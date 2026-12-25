# Gate (stage keep, E-984, finding 952; compiler §7.6): a trimmed binary has the member's method where the caller that needs it took the answer of another
# caller's inference. Two callers of one call at a constant, over a set that gains a member in a later round of the build; the second caller is inlined (b1), it
# is not (b2), and the call is an operation of the trait (b3). Each is built with `--trim=safe`, and its binary prints what its session prints.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n307_trimmed_member_by_answer.jl
using Test
const review = joinpath(@__DIR__, "..", "kept-review")
said = read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(review, "trim.jl")) $([joinpath(review, "trim", "b$i.jl") for i in 1:3])`, String)
@testset "n307: a trimmed member by an answer" begin
    @test count("build accepted", said) == 3 || (println(said); false)
    @test count(r"^   same "m, said) == 6 && !contains(said, "DIFFERENT") || (println(said); false)
end
println("n307_trimmed_member_by_answer: OK")
