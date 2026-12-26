# n354 (finding 1025; stage turn; traits §14, compiler §2.7): with the bounds engine on, a method that is not public is no entry of its module's check. One that an entry reaches is read there; one that
# none reaches is asked at its call, from the module or outside it, as the code of any method in the mode that no check read. In a session and in a process that loads the module's image.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n354_what_no_check_read_asks_at_its_call.jl
if get(ENV, "N354", "") == ""
    p = "@:$(abspath(joinpath(@__DIR__, "..", "ne10", "prefs-on"))):@stdlib"
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, "N354" => "1", "JULIA_LOAD_PATH" => p); stdout, stderr))
    exit(ok ? 0 : 1)
end
using Test, TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
load(n, body, opts = "@enforce_fully_typed @trait_module") = try quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n$opts\n$body\nend")); nothing catch e; unwrap(e) end
at(M, f, xs...) = Base.invokelatest(() -> getglobal(getglobal(Main, M), f)(xs...))
const BODY = "public good\nstruct H; data::AbstractVector; end\ntotal(h::H) = sum(h.data)\nunread(x::Int) = x + 1\nhelp(x::Int) = 2x\ngood(x::Int)::Int = help(x)"
asks(M, f) = ccall(:jl_method_asks_at_run, Cint, (Any,), only(methods(getglobal(M, f)))) != 0
function check(M)
    @test Base.invokelatest(() -> M.good(3)) == 6
    @test !asks(M, :good) && !asks(M, :help)                        # read
    @test asks(M, :total) && asks(M, :unread)                       # not read
    @test_throws NotFullyTypedError Base.invokelatest(() -> M.total(M.H([1, 2])))
    @test Base.invokelatest(() -> M.unread(1)) == 2                 # fully typed at its call: nothing to refuse
end
@testset "in a session" begin
    @test load(:Strict1, BODY) === nothing
    check(Main.Strict1)
end
@testset "from an image" begin
    d = mktempdir(); mkpath(joinpath(d, "StrictImg", "src"))
    write(joinpath(d, "StrictImg", "Project.toml"), "name = \"StrictImg\"\nuuid = \"7d0f3a52-6a7e-4c1c-9b1e-3540000000f4\"\nversion = \"0.1.0\"\n[deps]\nTraitWorld = \"$(Base.PkgId(TraitWorld).uuid)\"\n")
    write(joinpath(d, "StrictImg", "src", "StrictImg.jl"), "module StrictImg\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$BODY\nend\n")
    push!(LOAD_PATH, d); pushfirst!(DEPOT_PATH, joinpath(d, "depot"))
    quiet(() -> @eval Main using StrictImg)
    check(Base.invokelatest(getglobal, Main, :StrictImg))
end
println("n354_what_no_check_read_asks_at_its_call: OK")
