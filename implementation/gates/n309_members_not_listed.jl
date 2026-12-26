# Gate (stage mem, E-989, findings 948, 955; compiler §7.6): where a closed build cannot list a set's members it says so, in one line that names the set and
# the place: a value made by C code of a type that nothing in the program names (`made1`), a set that still grows after the last round (`rounds17`). It never guesses. And a
# member that a build missed is named as the build's fault, with its set: by the binary, past a split's branches (`Core._split_rest`), and never as a `MethodError` of the
# program's. So ends a program whose member only evaluated code makes (`eval1`), and the check's answer names the line that evaluates as an assumption. And no image holds a
# task: a program that needs one is refused, wherever the task is (`task5` to `task7`), so a task's result needs no walk.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n309_members_not_listed.jl
using Test, TraitWorld
const mem = joinpath(@__DIR__, "..", "mem")
said = withenv("MEM" => "built", "MAXLOG" => "20000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(mem, "probes", p * ".jl") for p in ("made1", "rounds17", "nest1", "nest2", "nest3", "eval1", "task5", "task6", "task7", "made3", "made4", ("open$i" for i in 1:8)...)])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
struct Dog; end; struct Pet{T}; x::T; end
loud(x) = 1
@testset "n309: members that cannot be listed" begin
    for (p, line) in ("made1" => "saturated: Main.Animal: a value made by the C function `jl_call1`, whose type the program does not name, can reach it",
                      "rounds17" => "saturated: Main.Animal: it still has new members after the last of 16 rounds",
                      # (each member wrapped in a new one and put back: next's check called them fully typed, and its build refused them, finding 1031)
                      "nest1" => "saturated: Main.Src: it still has new members after the last of 16 rounds",
                      "nest2" => "saturated: Main.Src{Int64}: it still has new members after the last of 16 rounds",
                      "nest3" => "saturated: Main.Src{Int64}: it still has new members after the last of 16 rounds")
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") && contains(text, line) && contains(text, "Error #1: unresolved call") || (println(text); false)
    end
    for p in ("task5", "task6", "task7")
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") && contains(text, "Task cannot be serialized") && count("0 \"41\\n\"", text) == 2 || (println(text); false)
    end
    # (what such a call gives is counted nowhere, since no build takes a program that holds one: whatever runs its code)
    # (nor is an object that a method makes at its own parameter, where the call does not know it: `made3`, `made4`)
    for p in ("made3", "made4", ("open$i" for i in 1:8)...)
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") && contains(text, r"Error #1: unresolved") || (println(text); false)
    end
    text = get(parts, "eval1", "")
    said_so = "missed a member of Main.Animal: a value of type Main.Pet{"
    @test contains(text, "eval1: build accepted") && count(r"binary 1 ", text) == 2 && count(said_so, text) == 2 && count("(`eval`, `include`) made the value", text) == 2 || (println(text); false)
    S, A = Tuple{typeof(loud),Dog}, Tuple{typeof(loud),Any}
    @test Core._split_rest(S, A, loud, Dog()) === nothing
    e = try; Core._split_rest(S, A, loud, Pet(1)); catch err; err; end
    @test e isa ErrorException && contains(e.msg, "missed a member of Any: a value of type") && contains(e.msg, "Pet{Int64}") && contains(e.msg, "loud") && contains(e.msg, "a fault of the build")
    # (the last branch of a set with no member at all)
    e = try; Core._split_rest(Union{}, A, loud, Pet(1)); catch err; err; end
    @test e isa ErrorException && contains(e.msg, "missed a member of Any: a value of type") && contains(e.msg, "Pet{Int64}")
end
module Evaluating
    using TraitWorld
    function here()
        a = Core.eval(@__MODULE__, :(1 + 1))::Int
        b = @eval(2 + 2)::Int
        return a + b
    end
    none(d) = hasproperty(d, :a)
    plain(x::Int) = x + 1
end
@testset "n309: evaluated code is an assumption" begin
    lines(f, T) = [s.line for s in TraitWorld.fully_typed(f, T).evaluates]
    first_line = (@__LINE__) - 9
    @test lines(Evaluating.here, ()) == [first_line, first_line + 1]
    @test isempty(lines(Evaluating.plain, (Int,)))
    @test isempty(lines(Evaluating.none, (Dynamic,)))          # (what the library or Base evaluates is not the program's assumption)
    @test contains(sprint(show, MIME"text/plain"(), TraitWorld.fully_typed(Evaluating.here, ())), ":$first_line makes no member that the program does not name")
end
println("n309_members_not_listed: OK")
