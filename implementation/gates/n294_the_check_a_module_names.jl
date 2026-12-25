# Gate (stage whole, E-986, finding 902; traits §2, §14): `check = bounds` after `@enforce_fully_typed` names whose mode a module is in. Where the
# library is compiled with the bounds check, the module is checked by it: a wrong one is refused, a right one passes, an assumption of its own in it.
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
    ENGINE ? (@test e isa TraitWorld.BoundsCheckError) : (@test e === nothing && Base.invokelatest(() -> Main.Wrong.first_of([1])) === 2)
    # the option names a mode's check
    @test contains(sprint(showerror, load(:NoMode, right, "@trait_module check = bounds")), "write it after `@enforce_fully_typed`")
    @test contains(sprint(showerror, load(:Other, right, "@enforce_fully_typed @trait_module check = none")), "check = bounds")
end
if !ENGINE
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"),)
    run(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...))
    println("n294_the_check_a_module_names: OK")
end
