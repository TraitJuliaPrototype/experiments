# project: TraitWorld
# Gate (E-1011, findings 1115, 1120; traits §14): at known types a package's check asks what a build asks of the call. Two packages that no program can build from are refused at
# their own end, by the reviewer's cases (../engrev/cases/):
# - `config`: a setting read from a `Dict{Symbol,Any}` and given to `isequal` and `push!`: both left to dispatch;
# - `wide`: a method of `Base.count` for the package's own type returns a value of no known type, which another package's checked code counts with.
# The control: `fixed`'s and `member`'s packages pass.
#     julia --project=<TraitWorld> n373_a_known_type_asks_the_builds_question.jl
using Test
include(joinpath(@__DIR__, "..", "sole", "cases.jl"))
@testset "a known type asks the build's question" begin
    ok, s = said_by("config", "using A")
    @test !ok && occursin("the check of ConfigA refused 2 of 2 methods", s) && occursin("verbose", s) && occursin("columns!", s)
    ok, s = said_by("wide", "using A, B; println(:both)")
    @test ok && occursin("both", s)                     # neither knows the other
    ok, s = said_by("wide", "using C")
    @test !ok && occursin("the check of WideC refused 1 of 1 methods", s) && occursin("holes", s) && occursin("does not build", s)
    @test first(said_by("fixed", "using A, C")) && first(said_by("member", "using C"))
end
println("n373_a_known_type_asks_the_builds_question: OK")
