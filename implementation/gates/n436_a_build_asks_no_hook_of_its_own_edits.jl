# Gate (stage btime, E-1030; compiler §7.6): the build script replaces methods of Base for the output. These are the build's definitions, not the
# program's: the library's hooks are not asked about them, and its process does not compile the hooks again for each.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n436_a_build_asks_no_hook_of_its_own_edits.jl
using Test
const dir = mktempdir(); const trace = joinpath(dir, "trace")
const SCRIPT = normpath(joinpath(Sys.BINDIR, "..", "..", "test", "trimming", "juliac-buildscript.jl"))
const SYS = joinpath(Sys.BINDIR, "..", "lib", "julia", "sys.so")
write(joinpath(dir, "program.jl"), """
    using TraitWorld
    @trait Sized begin; size_of(x::Sized)::Int; end
    struct Box; n::Int; end
    @implement Sized Box begin; size_of(b::Box) = b.n; end
    @noinline twice(x::Sized) = 2 * size_of(x)
    (@main)(args::Vector{String})::Cint = (println(Core.stdout, twice(Box(length(args) + 1))); 0)
    """)
@testset "n436: a build asks no hook of its own edits" begin
    cmd = `$(joinpath(Sys.BINDIR, "julia")) -t 1 -J $SYS --compile-by-facts=no --startup-file=no --project=$(Base.active_project()) --trace-compile=$trace
           --output-o $(joinpath(dir, "o.a")) --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $SCRIPT $(joinpath(dir, "program.jl")) --output-exe true`
    log = IOBuffer(); p = run(pipeline(ignorestatus(cmd); stdout = log, stderr = log))
    @test p.exitcode == 0; p.exitcode == 0 || println(String(take!(log)))
    hooks = filter(contains(r"TraitWorld\.(_definition_hook|_check_ended|_named_parts_after|_member_hook|_check_at_load!|_report_at_load!)\b"), readlines(trace))
    @test isempty(hooks); foreach(println, hooks)
end
println("n436: OK")
