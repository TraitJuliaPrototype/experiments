# Gate (findings 452, 456, 483; stage ne10): what a checked package's verdict, kept in its image, rests on where the call is by a
# keyword, of a function given to `map`, or of a method of Base's reached by a value's type. Package GB calls GA in each way. With
# nothing changed every call passes on the kept verdicts, none checked again; after a change of the helper behind each, the
# call is refused. And a keyword method written after its module's end is checked at its keywords' declared types.
# (The control: at TraitWorld e5e2a9a the calls by keyword are refused in every case, and the wrong edit passes.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n231_keywords_and_given_code_images.jl      (packages and program: ../ne10/pkgs, ../ne10/n231.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "ne10")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:$D/prefs-on:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(ignorestatus(cmd("-e", "using TraitWorld, GA, GB")); stdout = devnull, stderr = devnull))
fails = String[]
for (k, n) in ("none" => 5, "kw" => 1, "map" => 1, "in" => 1, "opt" => 1, "edit" => 1)
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/n231.jl", k)); stdout = b, stderr = b)); s = String(take!(b))
    good = success(p) && !occursin("WRONG", s) && count(startswith("right"), split(s, '\n')) == n
    println(good ? "PASS " : "FAIL ", k); good || (println("    ", replace(first(rstrip(s), 3000), "\n" => "\n    ")); push!(fails, k))
end
isempty(fails) || (println("n231: FAILED: ", join(fails, ", ")); exit(1))
println("n231: OK")
