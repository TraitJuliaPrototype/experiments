# Gate (stage join, E-994, finding 980; compiler §9): a session at a prompt leaves what its checks found, and the next one loads it.
# At a prompt Julia loads some packages for itself (REPL, and with it Dates) and does not register them in `Base.loaded_modules`. A list of kept code that named one
# was lost in silence. Here: a session typed at a real prompt (../sch/prompt.py), then a second one, then a script, then a process that keeps nothing. The program also
# calls a package without an image, which no other process can find by its name: its code is left out and the rest of the list stays.
# Fails before: julia c6ebde54d0 with TraitWorld 5df2936 leaves no image.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n318_a_prompt_leaves_its_checks.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
const probe = joinpath(@__DIR__, "..", "join", "probes", "left_prompt.jl")
mkpath(joinpath(keeps_root, "Unnamed", "src"))
write(joinpath(keeps_root, "Unnamed", "Project.toml"), "name = \"Unnamed\"\nuuid = \"5b0a6d0e-7c39-4a56-9c67-318318318318\"\nversion = \"0.1.0\"\n")
write(joinpath(keeps_root, "Unnamed", "src", "Unnamed.jl"), "__precompile__(false)\nmodule Unnamed\n@noinline one_more(n::Int)::Int = n + 1\nend\n")
# (Dates is a registered package once the user says `using Dates`; as a dependency of a package at a prompt it is not)
mkpath(joinpath(keeps_root, "Dated", "src"))
write(joinpath(keeps_root, "Dated", "Project.toml"), "name = \"Dated\"\nuuid = \"5b0a6d0e-7c39-4a56-9c67-319319319319\"\nversion = \"0.1.0\"\n[deps]\nDates = \"ade2ca70-3891-5945-98fb-dc099432e06a\"\n")
write(joinpath(keeps_root, "Dated", "src", "Dated.jl"), "module Dated\nusing Dates\n@noinline leap(n::Int)::Int = (d = Dates.Date(2000 + n, 2, 28); Dates.isleapyear(d) ? Dates.dayofyear(d) : Dates.dayofquarter(d))\nend\n")
function written()
    timedwait(() -> isdir(keeps_checks) && !any(startswith("writer.p"), readdir(keeps_checks)) && any(endswith(".so"), readdir(keeps_checks)), 120) === :ok
end
function prompt()
    e = merge(copy(ENV), Dict("JULIA_LOAD_PATH" => "@:$keeps_root:@stdlib", "JULIA_DEPOT_PATH" => join([keeps_depot; DEPOT_PATH], ':'))); delete!(e, "JULIA_SESSION_STORE")
    d = mktempdir(); write(joinpath(d, "in.jl"), "#-- asked\ninclude($(repr(probe)))\n")
    run(pipeline(ignorestatus(setenv(`timeout -s KILL $LIMIT python3 -I $(joinpath(@__DIR__, "..", "sch", "prompt.py")) --log $d/out.txt $d/in.jl -- $(Base.julia_cmd()) --startup-file=no --history-file=no --banner=no --project=$(Base.active_project())`, e)); stdin = devnull, stdout = devnull, stderr = devnull))
    return isfile("$d/out.txt") ? read("$d/out.txt", String) : ""
end
said(s) = (m = match(r"^SAID (\w+) loaded (\S+) made (\d+) registered (\w+)"m, s); m === nothing ? (println("no answer:\n", s); ("", "", -1, "")) : (String(m[1]), String(m[2]), parse(Int, m[3]), String(m[4])))
@testset "n318: a prompt leaves its checks" begin
    session("-e", "using TraitWorld, Keeps, Dated")          # (the packages' images)
    first_ = said(prompt()); println("the first prompt: ", first_)
    @test first_[1] == "accepted" && first_[2] == "none" && first_[3] > 0
    @test first_[4] == "false"                               # (else the gate asks nothing: Dates is a package like any other)
    left = written(); println("an image left: ", left); @test left
    if left
        second = said(prompt()); println("the second prompt: ", second)
        @test second[1] == "accepted" && second[2] == "Dated+Keeps"         # (Dates is Dated's; Unnamed is in no list)
        @test second[3] < first_[3] ÷ 10
        script = said(session(probe)); println("a script: ", script)
        @test script[1:2] == second[1:2]
    end
    @test said(session("-e", "using TraitWorld; TraitWorld._KEEP_CHECKS[] = false; include($(repr(probe)))"))[1] == first_[1]
end
println("n318_a_prompt_leaves_its_checks: OK")
