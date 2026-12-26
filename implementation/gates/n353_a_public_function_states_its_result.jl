# n353 (finding 584; stage turn; traits §14.1, rule 5): with the bounds engine on, a public function of a module in `@enforce_fully_typed` states its result. A constructor `T(…)` states it by its
# name: it needs no written result where the check finds that it returns a `T`; one that returns anything else needs one. A function that is not public needs none.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n353_a_public_function_states_its_result.jl
if get(ENV, "N353", "") == ""
    p = "@:$(abspath(joinpath(@__DIR__, "..", "ne10", "prefs-on"))):@stdlib"
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, "N353" => "1", "JULIA_LOAD_PATH" => p); stdout, stderr))
    exit(ok ? 0 : 1)
end
using Test, TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
load(n, body, opts = "@enforce_fully_typed @trait_module") = try quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n$opts\n$body\nend")); nothing catch e; unwrap(e) end
at(M, f, xs...) = Base.invokelatest(() -> getglobal(getglobal(Main, M), f)(xs...))
text(e) = e === nothing ? "" : sprint(showerror, e)
@testset "rule 5 by the engine" begin
    e = load(:A1, "public f\nf(x::Int) = x + 1")
    @test e isa TraitWorld.PackageCheckError && occursin("Int64", text(e)) && occursin("f(x::Int", text(e))         # (and proposes the declaration)
    @test load(:A2, "public f\nf(x::Int)::Int = g(x)\ng(x::Int) = x + 1") === nothing                               # `g` is not public
    @test load(:B1, "public P\nstruct P; x::Int; y::Int; end\nP(x::Int) = P(x, x)") === nothing
    @test load(:B2, "public P\nstruct P{T}; x::T; y::T; end\nP(x::T) where {T <: FloatLike} = P{T}(x, x)") === nothing
    @test load(:B3, "public P\nstruct P; x::Int; end\nP(x::Bool) = x ? 1 : 0") isa TraitWorld.PackageCheckError
    @test load(:B4, "public P\nstruct P; x::Int; end\n(P(x::Bool)::Int) = x ? 1 : 0") === nothing
end
println("n353_a_public_function_states_its_result: OK")
