# n356 (deviation T-167; stage turn; traits §14.1, rules 5 and 6): a result written on a definition with keyword arguments or default values is stated of every method Julia makes of that
# definition: each is declared with it, and a run holds each to it. The refusal of a public method without a result proposes a line that can be written as it stands. Not asked for a result: a
# method whose result is what a function given to it returns, where no type variable of the signature names that result but the function's own.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n356_a_result_written_on_a_definition_with_defaults.jl
if get(ENV, "N356", "") == ""
    p = "@:$(abspath(joinpath(@__DIR__, "..", "ne10", "prefs-on"))):@stdlib"
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, "N356" => "1", "JULIA_LOAD_PATH" => p); stdout, stderr))
    exit(ok ? 0 : 1)
end
using Test, TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
load(n, body, opts = "@enforce_fully_typed @trait_module") = try quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n$opts\n$body\nend")); nothing catch e; unwrap(e) end
text(e) = e === nothing ? "" : sprint(showerror, e)
get_(M, f) = getglobal(getglobal(Main, M), f)
results(M, f) = Set{Any}(Base.unwrap_unionall(d.rt) for d in Base.invokelatest(TraitWorld.declared_signatures, get_(M, f)))
call(M, f, xs...; kw...) = Base.invokelatest(() -> get_(M, f)(xs...; kw...))
@testset "every method of the definition is declared" begin
    @test load(:K1, "export f\nf(x::Int, y::Int = 1)::Int = x + y") === nothing
    @test length(TraitWorld.declared_signatures(K1.f)) == 2 && results(:K1, :f) == Set{Any}([Int])
    @test load(:K2, "export f\nf(x::Int, y::Int = 1; k::Int = 2)::Int = x + y + k") === nothing
    @test length(TraitWorld.declared_signatures(K2.f)) >= 2 && results(:K2, :f) == Set{Any}([Int])
    @test call(:K2, :f, 1) == 4 && call(:K2, :f, 1, 2; k = 3) == 6
    @test load(:K3, "export f\n(f(x::Vector{T}, i::Int = 1; d::T = x[1])::T) where {T} = i > length(x) ? d : x[i]") === nothing
    @test call(:K3, :f, [1, 2]) == 1 && call(:K3, :f, ["a"], 2; d = "b") == "b"
    @test load(:K4, "export f\n(f(x::T, n::Int = 1, m::Int = 2; k::Int)::Vector{T}) where {T} = T[x for _ in 1:n]") === nothing          # (a keyword that must be given)
    @test call(:K4, :f, 1; k = 2) == [1]
end
@testset "the proposal can be written as it stands" begin
    for (n, sig, body) in ((:Q1, "f(x::Int, y::Int = 1)", "x + y"), (:Q2, "f(x::Vector{T}) where {T}", "x[1]"), (:Q3, "f(x::Vector{T}, y::T) where {T <: FloatLike}", "x[1] + y"),
                           (:Q4, "f(g::Callable{Tuple{},T}, v::Vector{T}) where {T}", "push!(v, g())"))      # (at the trait, not at its two kept forms)
        e = load(n, "export f\n$sig = $body"); @test e isa TraitWorld.PackageCheckError
        m = match(r"`(?:@declare )?(\(?f\([^`]*)`", text(e)); @test m !== nothing
        m === nothing || @test !occursin("Compiled", m[1])
        m === nothing || @test load(Symbol(n, :b), "export f\n$(m[1]) = $body") === nothing
    end
end
@testset "a result that is the argument's own" begin
    @test load(:R1, "export f\nf(g::Callable{Tuple{Int},R}, x::Int) where {R} = g(x)") === nothing
    @test load(:R2, "export f\nf(x::Int) = x + 1") isa TraitWorld.PackageCheckError
end
println("n356_a_result_written_on_a_definition_with_defaults: OK")
