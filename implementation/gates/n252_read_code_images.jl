# Gate (finding 545; stage chk1): Julia's code read at an open value (`any(p, v)`, `iterate(v)`, a pair taken apart) in packages with images.
# With nothing changed a caller passes on the kept verdicts, none checked again. A later package's method of the function handed on that
# keeps its declaration ends nothing; a plain package's that breaks it is an error where it runs; a later method for the package's own
# type of a function of Base's that was read (`isassigned`) ends the verdicts that rest on it, and no other; one of a function Base declares
# (`iterate`) that breaks the declaration ends none: the later package answers for it.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n252_read_code_images.jl      (packages and program: ../chk1/pkgs, ../chk1/n252.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk1")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(ignorestatus(cmd("-e", "using TraitWorld, BUse, BLateFine, BLateOwn, BLateBase")); stdout = devnull, stderr = devnull))
fails = String[]
for (k, n) in ("none" => 2, "BLateFine" => 4, "BLateOwn" => 4, "BLateBase" => 5)
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/n252.jl", k)); stdout = b, stderr = b)); s = String(take!(b))
    good = success(p) && !occursin("WRONG", s) && count(startswith("right"), split(s, '\n')) == n
    println(good ? "PASS " : "FAIL ", k); good || (println("    ", replace(first(rstrip(s), 3000), "\n" => "\n    ")); push!(fails, k))
end
isempty(fails) || (println("n252: FAILED: ", join(fails, ", ")); exit(1))
println("n252: OK")
