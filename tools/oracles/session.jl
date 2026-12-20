# The record-against-code oracle's session (W-195a, E-632): keep every optimized code the session makes, run one case
# of the fixed set, then read each recorded code instance against its kept code (`recordcode.jl`). Run with
# `JULIA_RECORD_SESSION=1` (a session records every frame) and `JULIA_RECORD_SHADOW=<file>` (reader 4: every call the
# build's verifier names in a check, against the record). The lines go to `ORACLE_RECORD_LOG` (appended).
#     julia --project=<env> session.jl <case> script <file.jl> [args...]   include a probe or a driver with its args
#     julia --project=<env> session.jl <case> program <app.jl> [args...]   include a program, run `main(args)`, then
#                                                                           the build's check of `main` (`fully_typed`)
# The scan runs at exit, so a probe that calls `exit` is read too.
include(joinpath(@__DIR__, "recordcode.jl"))
RecordCode.keep_code!()
const CASE = ARGS[1]
const MODE = ARGS[2]
const FILE = abspath(ARGS[3])
const REST = ARGS[4:end]
const LOG = get(ENV, "ORACLE_RECORD_LOG", "")
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
say("# oracle session ", CASE, " ", MODE, " ", FILE, " ", join(REST, " "), " | julia ", Base.GIT_VERSION_INFO.commit_short,
    " record session ", get(ENV, "JULIA_RECORD_SESSION", "-"), " shadow ", get(ENV, "JULIA_RECORD_SHADOW", "-"))
const DONE = Ref(false)
function finish()
    DONE[] = true
    try
        isdefined(CC, :TrimVerifier) && isdefined(CC.TrimVerifier, :shadow_flush) && CC.TrimVerifier.shadow_flush()
    catch e
        say("shadow_flush failed: ", e)
    end
    t0 = time()
    io = isempty(LOG) ? stdout : open(LOG, "a")
    c = Base.invokelatest(RecordCode.scan, io, CASE)
    io === stdout || close(io)
    say("record-a ", CASE, ": ", c["code instances"], " code instances, ", c["with a record"], " with a record, ",
        c["read"], " read, ", sum(v for (k, v) in c if startswith(k, "I1"); init = 0), " in I1's direction (",
        round(time() - t0; digits = 1), " s)")
end
atexit(() -> DONE[] || finish())
t0 = time()
empty!(ARGS); append!(ARGS, REST)
if MODE == "script"
    try
        Base.include(Main, FILE)
    catch e
        say("the script raised: ", first(sprint(showerror, e), 600))
    end
elseif MODE == "program"
    Base.include(Main, FILE)
    rc = try
        Base.invokelatest(getglobal(Main, :main), String[REST...])
    catch e
        say("the program raised: ", first(sprint(showerror, e), 300)); -1
    end
    say("the session's run: ", rc)
    # the build's check of `main` (reader 4 in a program's check)
    if isdefined(Main, :TraitWorld) || Base.find_package("TraitWorld") !== nothing
        @eval using TraitWorld
        rep = try
            Base.invokelatest(getglobal(TraitWorld, :fully_typed), getglobal(Main, :main), (Vector{String},))
        catch e
            say("fully_typed raised: ", first(sprint(showerror, e), 300)); nothing
        end
        rep === nothing || say("the program's check: fully typed ", Base.invokelatest(getglobal(TraitWorld, :isfullytyped), rep))
    end
else
    error("mode: script or program")
end
say("the case ran (", round(time() - t0; digits = 1), " s)")
finish()
# (an app's `@main` would run again at exit)
exit(0)
