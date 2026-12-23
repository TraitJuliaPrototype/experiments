# Gate (findings 643, 644; stage ftb): a check's rules are its task's. While a check runs, other threads compile; the check answers
# as it does alone, no compile of another thread takes its rules, and none is in progress after it. Three parts, each a process of
# its own (`../ftb/race/`): the interleaving made certain, no library (`steps.jl`); `fully_typed` beside another thread's compiles
# (`accept.jl`); `check_bounds` of a small module beside them, with the bounds engine compiled in (`bounds.jl`).
# (The control: at Julia 88aecd1552 with TraitWorld 4788f98 all three fail: a check accepted what it refuses alone in 199 of 1887
# answers, and the bounds check refused right code in 7714 of 8241.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n254_check_beside_compiles.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "ftb", "race")
const ON = "JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib")
bad = String[]
for (name, c) in ("steps" => `$J -t 2 --startup-file=no $D/steps.jl`,
                  "accept" => `$J -t 3 --startup-file=no --project=$P $D/accept.jl 15`,
                  "bounds" => addenv(`$J -t 3 --startup-file=no --project=$P $D/bounds.jl 15`, ON))
    b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); s = String(take!(b))
    print(s); success(p) && occursin("$name: OK", s) || push!(bad, name)
end
println("n254: ", isempty(bad) ? "OK" : "FAILED: " * join(bad, ", ")); exit(isempty(bad) ? 0 : 1)
