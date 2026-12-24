# target.jl <outdir>: the target session's program (../sch/sessions/target.jl: its definitions), and the same with what a user prints on the
# way; built, run, their sizes, and the texts beside the session's
using TraitWorld
out = abspath(ARGS[1]); mkpath(out); work = dirname(Base.active_project())
parts = split(read(joinpath(@__DIR__, "../sch/sessions/target.jl"), String), r"^#-- "m; keepempty = false)
code(p) = split(p, "\n"; limit = 2)[2]
defs = [code(p) for p in parts if occursin(r"^(\S.*\n)(#.*\n)*(function|struct|[a-z!]+\([^)]*\) = )", p)]
base = "using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics\n" * join(defs)
printing = replace(base, "function main(" => """
function look(file)
    t = TraitCSV.read(file, Visit)
    println(t); show(stdout, MIME"text/plain"(), t); println(); println(schema(t)); println(describe(t)); show(stdout, MIME"text/plain"(), describe(t)); println()
    d = dropmissing(t, :conc)
    fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
    println(fits); println("the fits: \$fits"); println(Dict(zip(unique(d.group), fits)))
    sol = simulate(fits)
    println(sol.t); show(stdout, MIME"text/plain"(), sol.u); println(); println(sol)
    fig = fitplot(d, sol); println(fig); show(stdout, MIME"text/plain"(), fig); println(); println(fig.axes)
    for line in first(readlines(file), 3); println(line); end
end
function main(""", "        analyze(args[1])\n" => "        look(args[1]); analyze(args[1])\n")
for (name, src) in (get(ENV, "ONLY", "") == "target" ? (("target", base),) : (("target", base), ("printing", printing)))
    file = joinpath(out, name * ".jl"); write(file, src); exe = joinpath(out, name)
    c = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e "include(\"$file\"); t = @elapsed make_executable(main, \"$exe\"); println(\"built in \", round(t; digits = 1), \" s\"); open(io -> redirect_stdout(() -> main([\"visit1.csv\"]), io), \"$exe.session\", \"w\")"`
    run(ignorestatus(Cmd(c; dir = work)))
    isfile(exe) || (println(name, ": NOT BUILT"); continue)
    run(pipeline(Cmd(`$exe visit1.csv`; dir = work); stdout = exe * ".binary")); run(`strip -o $exe.stripped $exe`)
    println(name, ": ", filesize(exe), " bytes, stripped ", filesize(exe * ".stripped"), "; text ", read(exe * ".session", String) == read(exe * ".binary", String) ? "the session's" : "DIFFERS")
end
