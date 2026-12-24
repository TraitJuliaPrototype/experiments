# Gate (findings 651, 652; stage pkb): in a process that writes an image, a module's check takes out all that is its own and nothing else.
# 1. A package whose module's end discharges an obligation (`readworld(::String)`, by `fully_typed`, whose check a session keeps): its image, loaded,
#    holds no code instance of a check.
# 2. A trimmed build whose script holds two fully typed modules: after them no code instance of a check is left (an object would hold it), and the code of
#    the check itself, compiled at the first module's end, still holds at the second's (code of the library that only names the stand-in family
#    `OpaqueBits{N}` is no code at a stand-in).
# Both with the present check and with the bounds engine (`drop_code!`, finding 653), whose own
#    compiled code does not end either (the control: 44 code instances of the library, 5 of these functions, where `drop_code!` takes every signature
#    that names the family).
# (The control: at TraitWorld 5987069 the image holds 548 of them, the build leaves 2048, and the check's code is ended at the first module's end.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n255_check_ends_its_own_code.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "pkb", "gate")
const SYS = joinpath(Sys.BINDIR, "..", "lib", "julia", "sys.so")
const OUT = "load: the checks' code instances in the image: 0\n", "build: the checks' code instances left: 0; the check's own code held\n"
# each with the engine of the library's setting, and with the bounds engine compiled in (`../ne8/prefs-on`), a depot of its own for each
function both(engine)
    depot = mktempdir(); prefs = engine ? string(":", joinpath(@__DIR__, "..", "ne8", "prefs-on")) : ""
    env = ("JULIA_LOAD_PATH" => string("@:", D, prefs, ":@stdlib"), "JULIA_DEPOT_PATH" => string(depot, ":", join(DEPOT_PATH, ":")), "JULIA_PKG_OFFLINE" => "true")
    function run_(c, kind)
        b = IOBuffer(); p = run(pipeline(ignorestatus(addenv(c, env..., "LEFT_KIND" => kind)); stdout = b, stderr = b)); s = String(take!(b)); print(s)
        return success(p) ? s : ""
    end
    println("## ", engine ? "the bounds engine compiled in" : "the library's setting")
    load = run_(`$J -t 1 --startup-file=no --project=$P $D/left.jl`, "load")
    build = run_(`$J -t 1 -J $SYS --startup-file=no --project=$P --output-o $(joinpath(depot, "x.a")) --output-incremental=no --experimental --trim=safe $D/left.jl`, "build")
    return occursin(OUT[1], load) && occursin(OUT[2], build) && occursin("build: the check's among it: 0\n", build)
end
ok = [both(e) for e in (false, true)]
println("n255: ", all(ok) ? "OK" : "FAILED"); exit(all(ok) ? 0 : 1)
