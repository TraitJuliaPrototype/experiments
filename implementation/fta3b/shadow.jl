# FT-A3 (b), E-600: the comparison set of the design's §9 run with the record's shadow log on (JULIA_RECORD_SHADOW). The
# log itself is written by the compiler (readers 4 and 1) and the library (readers 5 and 12); this script only runs the
# cases, as E-597's probe ran them (../fta3/probe2.jl), and prints the shadow's totals and the writer's cost at the end.
#     JULIA_RECORD_SHADOW=<log> julia -t1 --startup-file=no --project=<env> shadow.jl rows [ids…] | cprows | session |
#                                                                                      tablecore | odecore
# Each case starts afresh: a preempted job is run again.
using TraitWorld, Test
const CC = Base.Compiler
const TW = TraitWorld
const CORPUS = joinpath(@__DIR__, "..", "must-refuse", "rows")
isdefined(CC, :CallRecord) || error("this Julia keeps no record of calls (julia branch fta3a or later)")
CC.record_shadow_path() === nothing && error("JULIA_RECORD_SHADOW is not set")
say(xs...) = (println(xs...); flush(stdout))

function load_row(id)
    for f in sort(readdir(CORPUS))
        endswith(f, ".jl") || continue
        r = Base.include(Module(), joinpath(CORPUS, f))
        r.id == id && return r
    end
    error("no row $id")
end

# a row's package checked in `@warn_not_fully_typed` (the same check: the package defines, so its program is checked
# too), then its program's check (`fully_typed`: the walk, reader 12; the program's closed check, reader 4)
function run_row(r)
    say("== row ", r.id, ": ", r.way)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    try
        Test.collect_test_logs(() -> include_string(Main, src))
    catch e
        say("  the package raised: ", first(sprint(showerror, e), 200))
    end
    haskey(r, :program) || return
    run_program(r.program)
end
function run_program(program)
    Test.collect_test_logs(() -> include_string(Main, program))
    pname = Symbol(match(r"module\s+(\w+)", program).captures[1])
    P = Base.invokelatest(getglobal, Main, pname)
    mainf = Base.invokelatest(getglobal, P, :main)
    Base.invokelatest(precompile, mainf, (Vector{String},))
    rep = try Base.invokelatest(fully_typed, mainf, (Vector{String},)) catch e
        say("  fully_typed raised: ", first(sprint(showerror, e), 200)); nothing end
    rep === nothing || say("  the program's check: fully typed ", Base.invokelatest(isfullytyped, rep))
end

# E-597's added cases: CP1 to CP4 (constant frames, §2.3) and two programs with calls a session leaves to run time
const PROBE2 = joinpath(@__DIR__, "..", "fta3", "probe2.jl")
function probe2_const(name::String)
    src = read(PROBE2, String)
    i = findfirst("const $name = ", src)
    i === nothing && error("no $name in probe2.jl")
    ex, _ = Meta.parse(src, first(i))
    return Core.eval(Module(), ex.args[1].args[2])
end

function run_core(pkg::Symbol, sub::Union{Nothing,Symbol})
    @eval Main using $pkg
    M = Base.invokelatest(getglobal, Main, pkg)
    sub === nothing || (M = Base.invokelatest(getglobal, M, sub))
    t = @elapsed rep = Base.invokelatest(TW.check_fully_typed, M; own = true)
    say("  check_fully_typed(", M, "): fully typed ", Base.invokelatest(isfullytyped, rep), " (", round(t; digits = 1), " s)")
end

what = isempty(ARGS) ? "rows" : ARGS[1]
say("# E-600 shadow ", what, ": julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
    readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), ", node ", gethostname(), ", load ",
    strip(read("/proc/loadavg", String)), ", threads ", Threads.nthreads())
if what == "rows"
    ids = length(ARGS) > 1 ? ARGS[2:end] : split(read(joinpath(@__DIR__, "..", "fta3-review", "logs", "all-row-ids.txt"), String))
    for id in ids
        try run_row(load_row(String(id))) catch e
            say("  row ", id, " failed: ", first(sprint(showerror, e, catch_backtrace()), 1500))
        end
    end
elseif what == "cprows"
    for r in probe2_const("CP_ROWS")
        try run_row(r) catch e; say("  row ", r.id, " failed: ", first(sprint(showerror, e, catch_backtrace()), 1500)) end
    end
elseif what == "session"
    for name in ("SESSION_PROGRAM", "SESSION_PROGRAM_2")
        say("== ", name)
        try run_program(probe2_const(name)) catch e; say("  failed: ", first(sprint(showerror, e, catch_backtrace()), 1500)) end
    end
elseif what == "tablecore"
    run_core(:TraitTables, :TableCore)
elseif what == "odecore"
    run_core(:ODECore, nothing)
end
CC.TrimVerifier.shadow_flush()
say("\n# totals (reader 4: verifier, record, both, verifier only, record only; by line: verifier, record, both;",
    " records reached: records, rows, targets without a record, read at a constant's frame, read at both;",
    " reader 1: instances, alike, nortsite cleared, nodyncall cleared; reader 5: hook, replayed, both, and without module",
    " prefixes; reader 12: walk, record, both, causes alike, by line walk, record, both)")
for (k, v) in sort!(collect(CC.TrimVerifier.shadow_totals()); by = first)
    say(rpad(k, 34), " ", v)
end
