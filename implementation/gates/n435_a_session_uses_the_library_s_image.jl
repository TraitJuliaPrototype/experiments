# Gate (stage btime, E-1030; compiler §2.6, §7.6): the library's code that runs at a load, at a definition and at an input of the prompt is in its
# image, and every process uses it:
# - a script and a prompt compile none of it at `using`, at the next inputs or at a definition;
# - nor does a process under `--trim`, which runs code of its own beside the output it writes: only the output is compiled without facts.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n435_a_session_uses_the_library_s_image.jl
using Test
include("util.jl")
const dir = mktempdir(); const trace = joinpath(dir, "trace")
const julia = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) --trace-compile=$trace`
# the library's own functions that the process compiled; `Main`'s and Julia's are not counted
library() = (ls = isfile(trace) ? readlines(trace) : String[]; rm(trace; force = true); filter(l -> occursin(r"^precompile\(Tuple\{(typeof\(|Type\{)TraitWorld\.", l), ls))
const program = """
    using TraitWorld
    struct V; a::Int; end
    f(x::V) = x.a
    f(V(1)) == 1 || exit(3)
    """
@testset "n435: a session uses the library's image" begin
    script = joinpath(dir, "script.jl"); write(script, program)
    for flags in (``, `--compile-by-facts=no`, `--compile-by-facts=no --experimental --trim=safe`)
        @test success(`$julia $flags $script`)
        found = library(); @test isempty(found); foreach(println, found)
    end
    p = at_prompt(`$julia --banner=no --history-file=no`)
    for input in ("using TraitWorld", "a = 1", "f(x) = x + a", "f(2)"); enter(p, input); end
    leave(p)
    found = library(); @test isempty(found); foreach(println, found)
end
println("n435: OK")
