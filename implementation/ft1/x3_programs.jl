# X-3 (W-192 FT-1, rule 15): the "no method" statements that `fully_typed` at each demonstrator's `main` lists, with
# the calls that reach them. The programs and their environment are gate n74's (w134/env_demo, its library replaced
# by the tree this script runs with).
#     julia --project=<TraitWorld tree> x3_programs.jl        PROGRAMS="ode ode_cb" chooses some
const U = normpath(joinpath(@__DIR__, ".."))
const R = normpath(joinpath(U, "..", ".."))
const APPS = Dict("table" => "w135/apps/table.jl", "plot" => "w135/apps/plot.jl", "report" => "w135/apps/report.jl",
                  "ode" => "w135/apps/ode.jl", "ode_cb" => "w158/port/apps/ode_cb.jl")
const PROGRAMS = split(get(ENV, "PROGRAMS", "table plot report ode ode_cb"))
lib = dirname(Base.active_project())
env = mktempdir()
run(`python3 $(joinpath(U, "w159", "mkenv.py")) $(joinpath(U, "w134", "env_demo")) $env $(joinpath(R, "TraitWorld"))=$lib`)
const CHECK = """
include(ARGS[1])
r = TraitWorld.fully_typed(Main.main, (Vector{String},))
println("fully typed ", TraitWorld.isfullytyped(r), ", sites ", length(r.sites), ", no method ", length(r.nomethods))
for s in r.nomethods
    println("NOMETHOD ", s.file, ":", s.line, "  ", first(replace(s.call, "\\n" => " "), 300), "  in ", s.code)
    for c in s.cause; println("    ", c); end
end
for x in r.refusals
    startswith(x, "no method") && println("    STATEMENT ", first(replace(x, "\\n" => " "), 600))
end
exit(0)      # (not the program's `@main`, which Julia runs after a script)
"""
for p in PROGRAMS
    t0 = time()
    cmd = addenv(`$(Base.julia_cmd()) --startup-file=no --project=$env -e $CHECK $(joinpath(U, APPS[p]))`,
                 "VERIFY" => "0", "TABLE_PLAIN" => "0", "REPORT_PLAIN" => "0", "ODE_PLAIN" => "0")
    out = IOBuffer()
    ok = success(pipeline(ignorestatus(cmd); stdout = out, stderr = out))
    s = String(take!(out))
    println("== ", p, " (", round(time() - t0; digits = 1), " s, exit ", ok ? 0 : 1, ")")
    println(join(filter(l -> startswith(l, "fully typed") || startswith(l, "NOMETHOD") || startswith(l, "    no method") || startswith(l, "    reached") || startswith(l, "    STATEMENT"), split(s, '\n')), '\n'))
    ok || println(join(last(split(s, '\n'), 8), '\n'))
    flush(stdout)
end
