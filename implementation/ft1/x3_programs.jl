# X-3 (W-192 FT-1, rule 15): the "no method" statements that `fully_typed` at each demonstrator's `main` lists, with
# the calls that reach them, in the report's three lists (FT-1b): refused, reported, counted elsewhere, each with its
# owner and the owners of the failing call's function and argument types. The programs and their environment are gate n74's (w134/env_demo, its library replaced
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
println("fully typed ", TraitWorld.isfullytyped(r), ", sites ", length(r.sites), ", no method refused ", length(r.nomethods),
        ", reported ", length(r.nomethods_reported), ", counted ", length(r.nomethods_elsewhere), " ", TraitWorld.nomethod_counts(r))
for (list, xs) in (("REFUSED", r.nomethods), ("REPORTED", r.nomethods_reported), ("COUNTED", r.nomethods_elsewhere))
    for s in xs
        println("NOMETHOD ", list, " ", s.file, ":", s.line, "  ", first(replace(s.call, "\\n" => " "), 300), "  owner ", s.owner,
                "  stakeholders ", join(string.(s.stakeholders), ","), "  in ", s.code)
        for c in s.cause; println("    ", c); end
    end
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
    println(join(filter(l -> startswith(l, "fully typed") || startswith(l, "NOMETHOD") || startswith(l, "    no method") || startswith(l, "    reached") || startswith(l, "    the call") || startswith(l, "    STATEMENT"), split(s, '\n')), '\n'))
    ok || println(join(last(split(s, '\n'), 8), '\n'))
    flush(stdout)
end
