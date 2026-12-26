# Gate (review of stage mem, finding 1051; compiler §7.6): a value whose type is computed when the program runs, a closure over a variable that the code knows by a set or not at
# all, is a member of the sets it reaches (a `Callable`'s, a task's function). The build either counts its types, and the binary gives what the session gives, or refuses the
# program. It never accepts it and lets the call raise. Fails on julia e846fe6e54 (14 of 19).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n343_members_of_types_made_at_run_time.jl
using Test, TraitWorld
const mem = joinpath(@__DIR__, "..", "mem"); const review = joinpath(mem, "review")
const controls = ["clo6", "timer0", "atexit1", "fieldrhs1", "pair2"]      # (right on julia e846fe6e54 too: the gate can pass)
const names_ = [controls..., "loopfs", "loopspawn", "loopspawn2", "fielddict", "clo3", "clo4", "clo8", "task_", "timer2", "atexit2", "pair1", "pair4", "pair5", "pair6"]
dir = mktempdir()
for f in ("programs2.txt", "programs4.txt", "programs11.txt"); run(`$(Base.julia_cmd()) --startup-file=no $(joinpath(review, "split.jl")) $(joinpath(review, f)) $dir`); end
said = withenv("MEM" => "built", "MAXLOG" => "3000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(dir, p * ".jl") for p in names_])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
@testset "n343: members of types made at run time" begin
    for p in names_
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") || contains(text, "$p: build accepted") && count(r"^   same .*session 0 "m, text) == 2 || (println(p, ": ", first(text, 500)); false)
    end
end
