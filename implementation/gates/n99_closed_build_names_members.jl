# Gate (W-192 FT-S2; compiler §7.6; the Fable review of 2026-12-11, §4; the review of FT-S2, §4 and U6): a closed build
# names every member by use whose method's result it cannot show within an operation's declared result, and counts it
# in its summary as a warning, so that a binary never differs from its session unannounced. A plain build (no
# `trim_program!`) of each program, its verifier's output read, then the binary linked and run:
# - wide.jl: a stream whose `write` the build cannot type (`Any`, wider): "Trim verify asserted n results …", naming
#   `write(::Wide, ::UInt8)`, its result and the declaration; the summary counts them; the binary, on the asserted
#   branch with a value within `Int`, exits 0;
# - wide2.jl: the same stream returning a `UInt`: asserted at build time, and the binary raises the assertion's
#   `TypeError` where the session returns the value (compiler §7.6's announced difference);
# - odd.jl: a stream whose `write` returns a `UInt` (disjoint): named as a warning, "returns UInt64, outside Int64";
#   not among the asserted (a program's build refuses it: gate n89).
# The programs: ../fts2/prog/{wide,wide2,odd}.jl.
#     julia n99_closed_build_names_members.jl
using Test
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROGS = let p = joinpath(@__DIR__, "..", "fts2", "prog"); isdir(p) ? p : joinpath(@__DIR__, "..", "prog") end
dir = mktempdir()
function build(name)
    o = joinpath(dir, "$name-o.a"); exe = joinpath(dir, name)
    out = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                                   --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER
                                   $(joinpath(PROGS, "$name.jl")) --output-exe true`); stdout = out, stderr = out))
    log = String(take!(out))
    p.exitcode == 0 || return p.exitcode, log, nothing
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    return 0, log, exe
end
function runbin(exe)
    o = joinpath(dir, "out")
    p = run(pipeline(ignorestatus(`$exe x`); stdout = o, stderr = o))
    return p.exitcode, read(o, String)
end
show_log(name, rc, log) = (println(name, ": build exit ", rc); foreach(l -> occursin(r"Trim verify|write\(", l) && println("    ", first(l, 300)), split(log, '\n')))
rc, log, exe = build("wide"); show_log("wide", rc, log)
@test rc == 0 && exe !== nothing
@test occursin(r"Trim verify asserted \d+ results? of", log)
@test occursin(r"`write\(::.*Wide, ::UInt8\)` returns Any, which the build cannot show within Int64", log)
@test occursin("write(::IO, ::UInt8)::Int64", log)
@test occursin(r"Trim verify finished with 0 errors, \d+ warnings? \(\d+ asserted results?\)", log)
code, out = runbin(exe); println("    binary on the asserted branch: exit ", code)
@test code == 0
rc, log, exe = build("wide2"); show_log("wide2", rc, log)
@test rc == 0 && exe !== nothing && occursin(r"Trim verify asserted \d+ results? of", log)
code, out = runbin(exe); println("    binary on the asserted branch: exit ", code, "; ", first(replace(out, r"\s+" => " "), 200))
@test code != 0 && occursin("TypeError", out)
sess = read(`$J --startup-file=no -e "include(\"$(joinpath(PROGS, "wide2.jl"))\"); main([\"x\"])"`, String)
println("    session: ", strip(sess))
@test occursin("n = 1 :: UInt64", sess)                 # the session returns the value
rc, log, _ = build("odd"); show_log("odd", rc, log)
@test rc == 0                                          # a plain build reports, refuses nothing
@test occursin(r"`write\(::.*OddIO, ::UInt8\)` returns UInt64, outside Int64", log)
@test !occursin("Trim verify asserted", log)
println("n99_closed_build_names_members: OK")
