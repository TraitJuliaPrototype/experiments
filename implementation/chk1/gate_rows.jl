# Gates n250 and n251: a program of ../chk1 whose lines are `ok|no <tab> <what> <tab> PASS|refused … <tab> <entries>`, in a process with the engine
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk1")
function rows(gate, file, least, refused, passes)
    b = IOBuffer(); c = addenv(`$J --startup-file=no --project=$P $D/$file`, "JULIA_LOAD_PATH" => "@:$D/../ne10/prefs-on:@stdlib")
    p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); s = String(take!(b)); bad = String[]; n = 0
    for l in split(s, '\n')
        f = split(l, '\t'); (length(f) >= 3 && f[1] in ("ok", "no")) || continue
        n += 1; pass = f[3] == "PASS"
        f[1] == "no" && startswith(f[3], r"does not load: LoadError: \w*(Implement|Ownership)Error") && continue      # (refused where it is written)
        length(f) >= 4 && f[4] != "0" || push!(bad, "read nothing: $l")
        f[1] == "ok" && !pass && !(f[2] in refused) && push!(bad, "a right one refused: $l")
        f[1] == "no" && pass && !(f[2] in passes) && push!(bad, "A WRONG ONE PASSES: $l")
        (f[1] == "ok" && pass && f[2] in refused || f[1] == "no" && !pass && f[2] in passes) && push!(bad, "no longer an exception: $l")
    end
    success(p) && n >= least && isempty(bad) || (foreach(println, bad); isempty(bad) && println(last(s, 3000)); println("$gate: FAILED ($n rows)"); exit(1))
    println("$gate: OK ($n rows; refused though right: $(length(refused)); passing though wrong: $(length(passes)))")
end
