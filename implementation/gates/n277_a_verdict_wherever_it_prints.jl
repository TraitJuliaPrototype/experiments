# Gate (stage sc2, E-980, finding 799; traits §14, §16): what is fully typed does not depend on where the session reads and prints. A session
# asks in turn with its streams files, pipes, a terminal, and streams of a type of its own:
# - `fully_typed`, `make_library` and `make_executable` give one answer on code that reads `stdin`, which all refuse (a terminal's line is
#   not known as fully typed code needs it), and `fully_typed` one on code that prints, which is fully typed;
# - code that reads no stream has the same number of code instances in its check as it has with no stream there.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n277_a_verdict_wherever_it_prints.jl
using Test
include("util.jl")
const dir = mktempdir()
const session = joinpath(dir, "session.jl")
write(session, """
using TraitWorld
reads(args::Vector{String}) = (println(readline(stdin)); 0)
cread(x::Cint)::Cint = (readline(stdin); x)
prints(args::Vector{String}) = (println("a ", length(args)); 0)
silent(args::Vector{String}) = length(args) % 7
struct Mine <: IO end
ENV["OWN"] == "1" && foreach(s -> setglobal!(Base, s, Mine()), (:stdin, :stdout, :stderr))
refused(f) = try f(); "built" catch e; e isa TraitWorld.BuildError ? "refused" : sprint(showerror, e) end
out = String[]
push!(out, string("silent ", isfullytyped(fully_typed(silent, (Vector{String},))), " ", any(contains("TTY"), TraitWorld._quick_statements(Any[Tuple{typeof(silent),Vector{String}}]))))
push!(out, string("prints ", isfullytyped(fully_typed(prints, (Vector{String},)))))
push!(out, string("reads ", isfullytyped(fully_typed(reads, (Vector{String},)))))
push!(out, string("cread ", isfullytyped(fully_typed(cread, (Cint,)))))
push!(out, string("library ", refused(() -> make_library([cread => (Cint, (Cint,))], joinpath("$dir", "lib")))))
push!(out, string("executable ", refused(() -> make_executable(reads, joinpath("$dir", "exe")))))
write(ENV["ANSWER"], join(out, "\\n"))
""")
const julia = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $session`
const expected = "silent true false\nprints true\nreads false\ncread false\nlibrary refused\nexecutable refused"
function answer(ask, name; own = false)
    file = joinpath(dir, name)
    ask(addenv(julia, "ANSWER" => file, "OWN" => own ? "1" : "0"))
    return read(file, String)
end
@testset "n277: a verdict wherever it prints" begin
    in = joinpath(dir, "in"); write(in, "line\n")
    @test answer(c -> run(pipeline(c; stdin = in, stdout = joinpath(dir, "o"), stderr = joinpath(dir, "e"))), "files") == expected
    @test answer(c -> read(pipeline(`echo line`, c, `cat`)), "pipes") == expected
    @test answer(c -> run(pipeline(c; stdin = in, stdout = joinpath(dir, "o"), stderr = joinpath(dir, "e"))), "own"; own = true) == expected
    @test answer("terminal") do c
        p = at_prompt(c; prompt = false)
        wait(p.process)
    end == expected
end
println("n277_a_verdict_wherever_it_prints: OK")
