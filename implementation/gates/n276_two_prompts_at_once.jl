# Gate (stage sc2, E-980, finding 761; traits §16): a build takes the definitions of its own session. Two real prompts are open
# at once; both write to one history file, and each finds the other's inputs in it.
# - each builds a function `main` that calls `greeting`, which both define: each program is its own session's;
# - a line of the history that was edited and not entered is not built;
# - so with what was defined before the library was loaded: a function, a constant and a type of one name in both;
# - an input that ended with an error, then its correction: the program holds the correction;
# - where the history cannot say whose of two definitions it is, the build refuses and shows them.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n276_two_prompts_at_once.jl
using Test
include("util.jl")
const dir = mktempdir()
const julia = `$(Base.julia_cmd()) --startup-file=no --banner=no --history-file=yes --project=$(Base.active_project())`
session() = at_prompt(addenv(Cmd(julia; dir), "JULIA_HISTORY" => joinpath(dir, "history.jl")))
build(p, name; quick = true) = enter(p, "make_executable(main, \"$name\"; quick = $quick)")
says(name) = read(`$(joinpath(dir, name))`, String)

@testset "n276: two prompts at once" begin
    a, b = session(), session()
    foreach(p -> enter(p, "using TraitWorld"), (a, b))
    for (p, s) in ((a, "a"), (b, "b"))
        enter(p, "greeting() = \"this is $s\"")
    end
    for p in (a, b)
        enter(p, "main(args::Vector{String}) = (print(greeting()); 0)")
    end
    build(a, "one"); @test says("one") == "this is a"
    build(b, "two"; quick = false); @test says("two") == "this is b"

    # an old line edited in the prompt and not entered
    enter(b, "level() = 1")
    write(b.terminal, "\e[A"); sleep(0.5); write(b.terminal, "0"); sleep(0.5); write(b.terminal, "\e[B"); sleep(0.5)
    enter(b, "main(args::Vector{String}) = (print(level()); 0)")
    build(b, "level"); @test says("level") == "1"

    # an input that ended with an error, and its correction
    @test contains(enter(a, "const LIMIT = undefinedthing()"), "UndefVarError")
    enter(a, "const LIMIT = 3")
    enter(a, "main(args::Vector{String}) = (print(LIMIT); 0)")
    # (that a command of the shell's mode failed says nothing of the input before it; the mode stays until it is left)
    write(a.terminal, ";false\r"); sleep(1); n = length(a.printed); write(a.terminal, "\x7f"); next_prompt(a, n)
    out = build(a, "three"); @test says("three") == "3" && !contains(out, "another session")
    foreach(leave, (a, b))

    # before the library
    a, b = session(), session()
    for (p, s, n) in ((a, "a", 1), (b, "b", 2))
        enter(p, "greeting() = \"this is $s\"")
        enter(p, "const N = $n")
        enter(p, "const M = [$n]")
        enter(p, "struct Held; x$n::Int; end")
        enter(p, "main(args::Vector{String}) = (print(greeting(), N, fieldnames(Held)); 0)")
    end
    foreach(p -> enter(p, "using TraitWorld"), (a, b))
    build(a, "four"); @test says("four") == "this is a1(:x1,)"
    build(b, "five"; quick = false); @test says("five") == "this is b2(:x2,)"
    enter(a, "main(args::Vector{String}) = (print(M); 0)")
    out = build(a, "six")
    @test contains(out, "may be another session's") && contains(out, "const M = [") && !ispath(joinpath(dir, "six"))
    enter(a, "const M = [1]")
    build(a, "six"); @test says("six") == "[1]"
    foreach(leave, (a, b))
end
println("n276_two_prompts_at_once: OK")
