# gates n268 and n269: a probe's output against the one kept in expected/, and a program compiled ahead against its session.
#     UPDATE=1 julia --project=<TraitWorld> <the gate>   writes expected/ (then read the difference)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = @__DIR__
lines(c) = (b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = devnull)); (split(chomp(String(take!(b))), '\n'), p.exitcode))
jl(f, a...) = `$J --startup-file=no --project=$P $D/$f.jl $a`
function gate(name, probe, build)
    bad = String[]
    got, e = lines(jl(probe)); file = "$D/expected/$probe.txt"
    get(ENV, "UPDATE", "") == "1" && (mkpath("$D/expected"); write(file, join(got, '\n'), '\n'))
    want = split(chomp(read(file, String)), '\n')
    e == 0 || push!(bad, "$probe.jl exits $e")
    for i in 1:max(length(got), length(want))
        a, b = get(want, i, "(no line)"), get(got, i, "(no line)")
        a == b || push!(bad, "$probe, line $i: expected `$(first(a, 200))`, got `$(first(b, 200))`")
    end
    ses, e1 = lines(jl(build)); x = tempname()
    _, e2 = lines(jl(build, x)); prog, e3 = isfile(x) ? lines(`$x`) : (["no program"], -1)
    (e1, e2, e3) == (0, 0, 0) || push!(bad, "$build.jl: exits $e1, its build $e2, the program $e3")
    ses == prog || push!(bad, "$build: the session says\n  $(join(ses, "\n  "))\nthe program\n  $(join(prog, "\n  "))")
    foreach(b -> println("FAIL ", b), bad)
    println(name, isempty(bad) ? ": OK ($(length(want) + length(ses)) lines)" : ": FAILED ($(length(bad)))"); exit(isempty(bad) ? 0 : 1)
end
