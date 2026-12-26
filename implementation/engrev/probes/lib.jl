# small sessions: `mod(name, text)` loads a fully typed module and says whether it passes; `run(expr)` runs a call
using TraitWorld
const TW = TraitWorld; const ENG = isdefined(TW, :Bounds); include(joinpath(@__DIR__, "../variant.jl"))
unwrap_(e) = e isa LoadError ? unwrap_(e.error) : e isa TaskFailedException ? unwrap_(e.task.result) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
clean(s) = replace(s, r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,10})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1")
function mod(name, text; mode = "@enforce_fully_typed @trait_module", n = 900)
    r = try quiet(() -> Base.invokelatest(include_string, Main, "module $name\nusing TraitWorld\n$mode\n$text\nend")); "PASSES" catch e
        e = unwrap_(e); string("REFUSED ", nameof(typeof(e)), ": ", first(clean(sprint(showerror, e)), n)) end
    println("$name: $r"); r == "PASSES"
end
function run(s::String; n = 300)
    r = try repr(Base.invokelatest(include_string, Main, s)) catch e; e = unwrap_(e); "RAISES " * string(nameof(typeof(e))) * ": " * clean(first(sprint(showerror, e), n)) end
    println("    $s  =>  ", first(r, n))
end
function typed(s::String; n = 500)         # the closed check at a call's types
    ex = Meta.parse(s); f = Base.invokelatest(Core.eval, Main, ex.args[1]); as = Any[Base.invokelatest(Core.eval, Main, a) for a in ex.args[2:end]]
    r = Base.invokelatest(fully_typed, f, Tuple{map(Core.Typeof, as)...}); ok = Base.invokelatest(isfullytyped, r)
    print("    fully_typed $s: $ok"); ok ? println() : println("  ", first(clean(replace(Base.invokelatest(sprint, show, MIME"text/plain"(), r), r"\s+" => " ")), n))
    if ENG
        b = try Base.invokelatest(TW.Bounds.ask_build, Tuple{Core.Typeof(f), map(Core.Typeof, as)...}, Base.get_world_counter(), TW._build_base()) catch e; (; state = :raised, why = sprint(showerror, unwrap_(e))) end
        println("    ask_build: ", b.state, " ", first(clean(string(b.why)), n))
    end
end
