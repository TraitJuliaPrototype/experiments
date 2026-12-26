# project: TraitWorld
# Gate (E-1011, finding 1080; traits §14): a pass that read the types of calls from Julia's code, which declares nothing there, says how many. By the reviewer's packages
# (../engrev/cases/), which pass and whose programs raise: `rank2` sorts an open element (`isless`), `cond2` asks `any` of one.
# - the package's line at its end, `check_fully_typed(A)` and `fully_typed(main)` say it, and name the calls; the program raises there;
# - a package that asks Julia nothing (`member`) says `fully typed` alone.
#     julia --project=<TraitWorld> n376_a_pass_says_what_it_rests_on.jl
using Test
include(joinpath(@__DIR__, "..", "sole", "cases.jl"))
const GIVEN = r"fully typed, given \d+ calls? read from Julia's code"
@testset "a pass says what it rests on" begin
    for (c, name, E) in (("rank2", "best", "MethodError"), ("cond2", "complete", "TypeError"))
        ok, s = said_by(c, "using A"); @test ok && occursin(GIVEN, s)                # the package's line, at its end
        ok, s = said_by(c, "using TraitWorld, A; show(stdout, MIME\"text/plain\"(), check_fully_typed(A))")
        @test ok && occursin("given", s) && occursin("read from Julia's code", s) && occursin(name, s)
        ok, s = said_by(c, "using TraitWorld; include(PROG); r = fully_typed(main, (Vector{String},)); println(isfullytyped(r)); show(stdout, MIME\"text/plain\"(), r); println(); main(String[])")
        # (`cond2`: its package with an `any` that returns no `Bool` is refused, for Base declares `any`: stage own)
        @test !ok && (c == "cond2" ? occursin("PackageCheckError: the check of Cond2B", s) && occursin("any: result: returns Cond2B.Cond, outside the declared Bool", s) :
                      occursin("true", s) && occursin(GIVEN, s) && occursin(string(name, " ("), s) && occursin(E, s))
    end
    ok, s = said_by("member", "using TraitWorld; include(PROG); show(stdout, MIME\"text/plain\"(), fully_typed(main, (Vector{String},)))")
    @test ok && occursin("fully typed: main", s) && !occursin("given", s)
end
println("n376_a_pass_says_what_it_rests_on: OK")
