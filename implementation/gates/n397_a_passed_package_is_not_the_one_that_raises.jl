# project: TraitWorld
# Gate (E-1016, stage noread; findings 1080, 1090 to 1093; traits §14): the reviewer's packages (../engrev/cases/). Where the program of one raises, the package whose
# line is at fault is refused at that line, whatever a later package brings; those that are right pass and run. (`rank2` passed "given 1 call read from Julia's
# code" and raised a MethodError: gate n376, retired with the words.)
#     julia --project=<TraitWorld> n397_a_passed_package_is_not_the_one_that_raises.jl
using Test
include(joinpath(@__DIR__, "..", "sole", "cases.jl"))
@testset "a right package passes and runs" for c in ("fixed", "member", "para", "parser")
    M = load_case(c); @test M isa Module
    @test (redirect_stdout(() -> Base.invokelatest(program(M, c), String[]), devnull); true)
end
@testset "refused at its own line: $c" for (c, words) in (("rank", ("Case_rank.A refused", "best: ", "isless", "Comparable")), ("rank2", ("Case_rank2.A refused", "best: ", "isless", "Comparable")),
        ("cond2", ("Case_cond2.B refused", "any: result", "outside the declared Bool")), ("uniq", ("Case_uniq.B refused", "allunique: result", "outside the declared Bool")),
        ("heap", ("Case_heap.A refused", "topk: undeclared: nothing states what `something(")))
    s = load_case(c); @test !(s isa Module)
    s isa Module || (t = sprint(showerror, s); @test all(w -> occursin(w, t), words))
end
println("n397_a_passed_package_is_not_the_one_that_raises: OK")
