# The programs of stage ode's gates (n298 to n301): small packages, each a fully typed module, and a user's module that calls them. `right`: every
# module passes the package check, the program runs and builds. `wrong`: refused at the module named, before the user's. A program that
# passes and raises, or one refused only at the user's, fails the gate. (The form of n293_compositions.jl.)
using TraitWorld
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    haskey(ENV, "PAIRS_ENGINE") && (println("FAIL, no engine"); exit(1))
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"), "PAIRS_ENGINE" => "1")
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...); stdout, stderr)) ? 0 : 1)
end
const TW = TraitWorld
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
"The module's refusal, or nothing."
function load(n, body, using_ = "")
    try
        quiet(() -> include_stated(Main, "module $n\nusing TraitWorld\n$using_\n@enforce_fully_typed @trait_module\n$body\nend")); return nothing
    catch e
        return replace(sprint(showerror, unwrap(e)), r"\s+" => " ")
    end
end
const FAILS = Ref(0); const COUNT = Ref(0)
fail(n, s) = (FAILS[] += 1; println("FAIL ", n, ": ", first(s, 600)))
# `mods`: the packages in order, each `name => text` (it uses those before it by its own `using ..A`); `go`: the user's program
function load_all(mods)
    for (n, b) in mods
        u = join(["using ..$k" for (k, _) in Iterators.takewhile(x -> x[1] != n, mods)], "; ")
        r = load(n, b, u)
        r === nothing || return n => r
    end
    return nothing
end
function right(name, mods, go; grows = false)       # `grows`: the set the program makes has no last member, so a build refuses it, and `go` is asked at the module's end alone (a call of a method that is not public is asked as a build is)
    COUNT[] += 1
    r = load_all(mods)
    r === nothing || return fail(name, "refused at $(r[1]): $(r[2])")
    u = load("U", (grows ? "public go\n" : "") * "function go()\nprintln(devnull, \"\")\nreturn $go\nend", join(["using ..$k" for (k, _) in mods], "; "))
    u === nothing || return fail(name, "refused at the user's: $u")
    f = Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, :U), :go)
    x = try quiet(() -> Base.invokelatest(f)) catch e; return fail(name, "passes and raises: " * first(sprint(showerror, unwrap(e)), 300)) end
    x === true || return fail(name, "the program returns $x, not true")
    a = Base.invokelatest(TW.Bounds.ask_build, Tuple{typeof(f)}, Base.get_world_counter(), TW._build_base())
    grows && return a.state === :fails ? nothing : fail(name, "a build takes it, though its set grows without end")
    a.state === :builds || occursin("it splits over the members of", string(a.why)) || fail(name, "passes, runs and does not build: $(a.why)")
    return nothing
end
function wrong(name, at, why::Regex, mods)
    COUNT[] += 1
    r = load_all(mods)
    r === nothing && return fail(name, "every module passes")
    r[1] == at || return fail(name, "refused at $(r[1]), not at $at: $(r[2])")
    occursin(why, r[2]) || return fail(name, "refused for another reason: $(r[2])")
    return nothing
end
as_script(f) = dirname(abspath(f)) == normpath(joinpath(@__DIR__, "..", "gates"))      # (run as a script; in a session of ../ode/serve.sh it goes on)
done(gate) = (println(gate, FAILS[] == 0 ? ": OK ($(COUNT[]) programs)" : ": FAILED ($(FAILS[]) of $(COUNT[]))"); as_script(PROGRAM_FILE) ? exit(FAILS[] == 0 ? 0 : 1) : (FAILS[] = COUNT[] = 0))
