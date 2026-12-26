# n352 (finding 1026; stage turn; traits §14.3): after an edit in a session the engine asks first the lookups the edit ended. An entry whose questions are all answered as before keeps its
# verdict, and nothing of it is inferred again; one whose answer changed is checked again, and alone. A package's pass is asked where another's check asks for it, not at every check.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n352_an_edit_costs_what_it_changed.jl
if get(ENV, "N352", "") == ""
    p = "@:$(abspath(joinpath(@__DIR__, "..", "ne10", "prefs-on"))):@stdlib"
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, "N352" => "1", "JULIA_LOAD_PATH" => p); stdout, stderr))
    exit(ok ? 0 : 1)
end
using Test, TraitWorld
const B = TraitWorld.Bounds
again() = (n = B.RECHECKED[]; B.RECHECKED[] = 0; n)
ev(s) = include_string(Main, s)
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
refused(s) = try quiet(() -> ev(s)); false catch e; println(first(sprint(showerror, e), 300)); true end
quiet() do
    ev("module S; using TraitWorld; @enforce_fully_typed @trait_module; public top, twice, larger, plus\n(top(v::Vector{K})::Vector{K}) where {K} = sort(v)\ntwice(x::Int)::Int = 2x\n" *
       "larger(a::Float64, b::Float64)::Float64 = isless(a, b) ? b : a\nplus(a::Int, b::Int)::Int = a + b\nend")
    ev("module T; using TraitWorld; using ..S: S; @enforce_fully_typed @trait_module; public four\nfour(x::Int)::Int = S.twice(S.twice(x))\nend")
end
@testset "an edit costs what it changed" begin
    again()
    quiet(() -> ev("struct New; x::Int; end; Base.:+(a::New, b::New)::New = New(a.x + b.x)"))
    @test again() == 0                                                  # no lookup of an entry finds another method
    quiet(() -> ev("Base.isless(a::New, b::New)::Bool = a.x < b.x"))
    @test again() == 0                                                  # `top` sorts at an open element: the frames that asked are read again, and say what they said
    # an edit that changes what an entry runs is checked, and refused where it breaks it
    @test !refused("module S2; using TraitWorld; @enforce_fully_typed @trait_module; public f\nf(x::Int)::Int = h(x)\nh(x::Integer)::Int = 1\nend")
    @test refused("Core.eval(S2, :(h(x::Int) = Base.inferencebarrier(1)))")
    @test Base.invokelatest(() -> Main.S2.f(1)) == 1                    # (refused, the method went)
    again()
    # another module's check asks for the pass it uses, and for no other
    quiet(() -> ev("module U; using TraitWorld; using ..S: S; @enforce_fully_typed @trait_module; public six\nsix(x::Int)::Int = S.plus(S.twice(x), 2)\nend"))
    @test again() <= 1
    @test Base.invokelatest(() -> Main.U.six(2)) == 6
    @test B.passed(Main.S)
end
println("n352_an_edit_costs_what_it_changed: OK")
