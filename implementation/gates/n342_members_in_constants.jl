# Gate (review of stage mem, finding 1050; compiler §7.6): what a constant holds is counted wherever the program's code gets the constant from: a φ-node's operand (`phi1`,
# `phi2`, `phi4`, `phi5`), a statement whose result is the constant (`qual1`, `qual7`: `M.TABLE`), an answer of a call that is replaced by its constant (`qual4`, `qual5`,
# `cbranch`, `cbranch3`, `cdispatch`, `cval`), a task's result (`ctask`, `ctask2`). Each program is built and gives what its session gives. Fails on julia
# e846fe6e54 (14 of 18).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n342_members_in_constants.jl
using Test, TraitWorld
const mem = joinpath(@__DIR__, "..", "mem"); const review = joinpath(mem, "review")
const controls = ["phi3", "qual2", "qual3", "conce"]      # (right on julia e846fe6e54 too: the gate can pass)
const names_ = [controls..., "phi1", "phi2", "phi4", "phi5", "qual1", "qual4", "qual5", "qual7", "cbranch", "cbranch3", "cdispatch", "cval", "ctask", "ctask2"]
dir = mktempdir()
for f in ("programs5.txt", "programs7.txt", "programs10.txt"); run(`$(Base.julia_cmd()) --startup-file=no $(joinpath(review, "split.jl")) $(joinpath(review, f)) $dir`); end
said = withenv("MEM" => "built", "MAXLOG" => "3000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(dir, p * ".jl") for p in names_])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
@testset "n342: members in constants" begin
    for p in names_
        text = get(parts, p, "")
        @test contains(text, "$p: build accepted") && count(r"^   same .*session 0 "m, text) == 2 || (println(p, ": ", first(text, 500)); false)
    end
end
