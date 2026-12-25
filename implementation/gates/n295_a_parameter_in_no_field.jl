# Gate (stage whole, E-986, finding 903; the design of fully typed packages, rule 6): a struct's parameter that none of its fields mentions may be `Any`
# in a declared type: the type is concrete, and no value read from it is of an unknown type (a table that states no schema, `Table{Any}`). A
# parameter that a field mentions, a type of Core's and an abstract type stay refused at `Any`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n295_a_parameter_in_no_field.jl
using Test, TraitWorld
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    haskey(ENV, "PAIRS_ENGINE") && (println("FAIL, no engine"); exit(1))
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"), "PAIRS_ENGINE" => "1")
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...); stdout, stderr)) ? 0 : 1)
end
struct Tab{S}; names::Vector{String}; end                       # S in no field
struct Box{T}; x::T; end
struct Deep{T}; x::Vector{T}; end
struct Bound{V <: AbstractVector, T}; x::V; end                 # T in no field, nor in V's bound
struct Tied{T, V <: AbstractVector{T}}; x::V; end               # T in the bound of a field's type
D = TraitWorld.is_declared_type
@testset "rule 6: a parameter in no field" begin
    @test D(Tab{Any}) && D(Vector{Tab{Any}}) && D(Bound{Vector{Int}, Any}) && D(Tab{Int})
    @test !D(Box{Any}) && !D(Deep{Any}) && !D(Tied{Any, Vector{Any}}) && !D(Tab{Real}) && !D(Tab{Vector{Any}})
    @test !D(Vector{Any}) && !D(Memory{Any}) && !D(Ref{Any}) && !D(AbstractVector{Any}) && !D(Dict{String, Any})
end
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
load(n, body) = try
    Base.with_logger(() -> include_string(Main, "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$body\nend"), Base.CoreLogging.NullLogger()); nothing
catch e; unwrap(e) end
const TAB = "public empty\nstruct Tab{S}; names::Vector{String}; end\n"
@testset "a package that declares it" begin
    @test load(:T1, TAB * "empty()::Tab{Any} = Tab{Any}(String[])\nwidth(t::Tab)::Int = length(t.names)\nrun()::Int = width(empty())") === nothing
    @test Base.invokelatest(() -> Main.T1.run()) == 0
    @test load(:T2, "public empty\nstruct Box{T}; x::T; end\nempty()::Box{Any} = Box{Any}(1)") isa TraitWorld.DeclarationError
end
println("n295_a_parameter_in_no_field: OK")
