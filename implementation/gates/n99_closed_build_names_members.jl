# Gate (W-192 FT-S2; compiler §7.6; the Fable review of 2026-12-11, §4): a closed build names every member by use whose
# method's result it cannot show within an operation's declared result, so that a binary never differs from its session
# unannounced. A plain build (no `trim_program!`) of each program, its verifier's output read:
# - wide.jl: a stream whose `write` the build cannot type (`Any`, wider): "Trim verify asserted n results …", naming
#   `write(::Wide, ::UInt8)`, its result and the declaration; the build succeeds;
# - odd.jl: a stream whose `write` returns a `UInt` (disjoint): named as a warning, "returns UInt64, outside Int64";
#   not among the asserted (a program's build refuses it: gate n89).
# The programs: ../fts2/prog/{wide,odd}.jl.
#     julia n99_closed_build_names_members.jl
using Test
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROGS = let p = joinpath(@__DIR__, "..", "fts2", "prog"); isdir(p) ? p : joinpath(@__DIR__, "..", "prog") end
dir = mktempdir()
function build(name)
    o = joinpath(dir, "$name-o.a")
    out = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                                   --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER
                                   $(joinpath(PROGS, "$name.jl")) --output-exe true`); stdout = out, stderr = out))
    return p.exitcode, String(take!(out))
end
rc, log = build("wide")
println("wide: exit ", rc); foreach(l -> occursin(r"Trim verify|write\(", l) && println("    ", first(l, 300)), split(log, '\n'))
@test rc == 0
@test occursin(r"Trim verify asserted \d+ results? of", log)
@test occursin(r"`write\(::.*Wide, ::UInt8\)` returns Any, which the build cannot show within Int64", log)
@test occursin("write(::IO, ::UInt8)::Int64", log)
rc, log = build("odd")
println("odd: exit ", rc); foreach(l -> occursin(r"Trim verify|write\(", l) && println("    ", first(l, 300)), split(log, '\n'))
@test rc == 0                                          # a plain build reports, refuses nothing
@test occursin(r"`write\(::.*OddIO, ::UInt8\)` returns UInt64, outside Int64", log)
@test !occursin("Trim verify asserted", log)
println("n99_closed_build_names_members: OK")
