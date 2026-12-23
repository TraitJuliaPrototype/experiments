# Gate (traits §6.8; compiler §7.6; E-952): a trimmed build judges a definition as a session does. A program's own method
# of a declared function of Base's whose result lies outside the declaration (`show` returning an `Int`) is reported in
# both, with the same words; the methods of Base the build's script replaces are not judged, as a method evaluated into
# Base in a session is not: the library's rule 10 compiles nothing for a program that defines no such method.
#     julia --project=<TraitWorld> n247_build_judges_definitions_as_a_session.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const SYS = joinpath(normpath(joinpath(Sys.BINDIR, "..", "lib")), "julia", "sys.so")
const PROJ = dirname(Base.active_project())
fails = String[]
check(ok, what) = ok || push!(fails, what)
dir = mktempdir()
prog(name, body) = (f = joinpath(dir, name * ".jl"); write(f, body); f)
MAIN = "function (@main)(args::Vector{String})::Cint\n    println(Core.stdout, \"ran\")\n    return 0\nend\n"
bad = prog("bad", "using TraitWorld\nstruct Lamp; x::Int; end\nBase.show(io::IO, l::Lamp) = l.x\n" * MAIN)
none = prog("none", "using TraitWorld\n" * MAIN)
env = copy(ENV); env["JULIA_PKG_OFFLINE"] = "true"
session(f) = read(setenv(ignorestatus(`$J -t 1 --startup-file=no --project=$PROJ $f`), env), String)
function run_(cmd)
    out = joinpath(dir, "out")
    p = run(pipeline(setenv(ignorestatus(cmd), env); stdout = out, stderr = out))
    return p.exitcode, read(out, String)
end
function build(f)
    tr = f * ".trace"
    c, o = run_(`$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ --trace-compile=$tr
        --output-o $f.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $f --output-exe true`)
    return c, o, read(tr, String)
end
words = "outside Nothing, the declared result of"
sc, so = run_(`$J -t 1 --startup-file=no --project=$PROJ $bad`)
check(sc == 0 && count(words, so) == 1, "the session reports `show`'s result once: exit $sc\n$so")
bc, bo, bt = build(bad)
check(bc == 0 && count(words, bo) == 1, "the build reports `show`'s result once: exit $bc\n$bo")
line(o) = (i = findfirst(words, o); i === nothing ? "" : (l = split(o[1:first(i)], '\n')[end]; replace(l, r"^[^`]*" => "")))
check(line(so) == line(bo) != "", "the same words: `$(line(so))` and `$(line(bo))`")
nc, no, nt = build(none)
check(nc == 0 && !occursin(words, no), "a build with no such method reports none: exit $nc\n$no")
check(!occursin("_rule10_after_definition", nt), "a build with no such method compiles rule 10's check:\n" *
      join(filter(contains("_rule10_after_definition"), split(nt, '\n')), "\n"))
foreach(f -> println("  FAIL ", f), fails)
println(isempty(fails) ? "n247_build_judges_definitions_as_a_session: OK" : "n247_build_judges_definitions_as_a_session: FAILED")
exit(isempty(fails) ? 0 : 1)
