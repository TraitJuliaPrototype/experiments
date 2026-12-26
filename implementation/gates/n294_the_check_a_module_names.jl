# Gate (stage whole, E-986, finding 902; traits §2, §14): `check = bounds` after `@enforce_fully_typed` names whose mode a module is in. Where the
# library is compiled with the bounds check, the module is checked by it: a wrong one is refused, a right one passes, an assumption of its own in it.
# A module that passed is settled (finding 908): its mark stays, for checks and builds, and its code is compiled without the mode's question, in a session and
# in a package's image, code compiled ahead for a member too. A method defined in it later that no check reads asks, in this session and in one that loads its image.
# Where it is not (as users get the library), the module is a trait module like any other: it loads and runs, and no other check refuses it.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n294_the_check_a_module_names.jl
using Test, TraitWorld
const ENGINE = isdefined(TraitWorld, :Bounds)
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
load(n, body, opts = "@enforce_fully_typed @trait_module check = bounds") = try
    Base.with_logger(() -> include_string(Main, "module $n\nusing TraitWorld\n$opts\n$body\nend"), Base.CoreLogging.NullLogger()); nothing
catch e; unwrap(e) end
include_string(Main, "module Plain\nhalf(x) = x / 2\nend")
right = "using ..Plain: Plain\npublic halved, total\nhalved(x::Float64)::Float64 = @assume Plain.half(x)::Float64\nfunction total(v::Vector{T})::T where {T <: FloatLike}\n    s = zero(T)\n    for x in v; s += x; end\n    return s\nend"
wrong = "public first_of\nfirst_of(v::Vector{Int})::Int = (w = Any[v[1]]; w[1] + 1)"
@testset "check = bounds, the check $(ENGINE ? "" : "not ")compiled in" begin
    @test load(:Right, right) === nothing
    @test Base.invokelatest(() -> Main.Right.halved(3.0) === 1.5 && Main.Right.total([1.0, 2.0]) === 3.0)
    @test length(Base.invokelatest(assumptions, Main.Right; own = true)) == 1
    e = load(:Wrong, wrong)
    ENGINE ? (@test e isa TraitWorld.PackageCheckError) : (@test e === nothing && Base.invokelatest(() -> Main.Wrong.first_of([1])) === 2)
    # settled, or not
    asks(m) = ccall(:jl_method_asks_at_run, Cint, (Any,), m); mode(M) = ccall(:jl_get_module_trait_options, Cint, (Any,), M) & 48
    reached = Ref(0); hook(site) = (reached[] += 1; TraitWorld._fully_typed_hook(site)); ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), hook)
    kinds = "public kinds\nfunction kinds(v::Vector{T})::Int where {T}\n    seen = Set{T}()\n    for x in v; push!(seen, x); end\n    return length(seen)\nend"
    @test load(:Settled, kinds) === nothing
    S = Base.invokelatest(getglobal, Main, :Settled); f = Base.invokelatest(getglobal, S, :kinds)
    @test mode(S) == (ENGINE ? 32 : 0)
    @test asks(only(methods(f))) == 0 && Base.invokelatest(f, Any[1, "a", 1]) == 2 && reached[] == 0
    if ENGINE
        Core.eval(S, :(again(v::Vector{T}) where {T} = kinds(v) + length(Set{T}(v)))); g = Base.invokelatest(getglobal, S, :again)
        @test asks(only(methods(g))) == 2
        @test_throws TraitWorld.NotFullyTypedError Base.invokelatest(g, Any[1, "a", 1])
        @test reached[] == 1
        Core.eval(S, :(module Sub; public own; own(x::Int)::Int = x; const BEFORE = ccall(:jl_method_asks_at_run, Cint, (Any,), only(methods(own))); end))
        @test Base.invokelatest(() -> (Main.Settled.Sub.BEFORE, asks(only(methods(Main.Settled.Sub.own))))) == (2, 0)      # a submodule's check is its own
        Core.eval(Main, :(module Own; using TraitWorld; @enforce_fully_typed @trait_module check = bounds; public both, one
            one(x::Int)::Int = x; @enforce_fully_typed (both(v::Vector{T})::Bool) where {T} = isequal(v[1], v[2]); end))
        @test Base.invokelatest(() -> (asks(only(methods(Main.Own.one))), asks(only(methods(Main.Own.both))))) == (0, 2)
        # a module whose check did not pass
        Base.with_logger(() -> Core.eval(Main, :(module Warned; using TraitWorld; @warn_not_fully_typed @trait_module check = bounds; public first_of
            first_of(v::Vector{Int})::Int = (w = Any[v[1]]; w[1] + 1); end)), Base.CoreLogging.NullLogger())
        @test Base.invokelatest(() -> asks(only(methods(Main.Warned.first_of)))) == 1
        # an image: the package's entries, a member's code compiled ahead, and a method defined in a session that loads it
        ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(@__DIR__, "..", "whole", "probes", "settled.jl"))`,
            "JULIA_DEPOT_PATH" => join([mktempdir(); DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":", joinpath(@__DIR__, "..", "whole", "probes"), ":@stdlib")); stdout, stderr))
        @test ok
    end
    # the option names a mode's check
    @test contains(sprint(showerror, load(:NoMode, right, "@trait_module check = bounds")), "write it after `@enforce_fully_typed`")
    @test contains(sprint(showerror, load(:Other, right, "@enforce_fully_typed @trait_module check = none")), "check = bounds")
end
if !ENGINE
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"),)
    run(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...))
    println("n294_the_check_a_module_names: OK")
end
