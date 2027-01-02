# The package check of one version of Groups, and the option `unions = true`, in words.
#   julia --project=<TraitWorld> check1.jl <file> [variant of variants.jl]
using TraitWorld
const B = TraitWorld.Bounds
include("variants.jl")
src = VARIANT[get(ARGS, 2, "first")](replace(read(ARGS[1], String), "@enforce_fully_typed @trait_module" => "@warn_not_fully_typed @trait_module"))
haskey(ENV, "LOUD") ? include_string(Main, src, basename(ARGS[1])) : redirect_stderr(() -> include_string(Main, src, basename(ARGS[1])), devnull)
flat(x, n = 420) = first(replace(string(x), r"\s+" => " "), n)
Base.invokelatest() do
    M = Main.Groups
    r = check_fully_typed(M; unions = true)
    println(flat(sprint(show, MIME("text/plain"), r), 20000) |> s -> replace(s, " • " => "\n • "))
    println("---- entry by entry")
    for v in B.check_bounds(M).verdicts
        println(rpad(string(v.method.name), 12), " line ", v.method.line, "  ", v.verdict)
        for f in unique(f -> (f.kind, string(f.what), f.line), v.faults); println("      ", f.kind, " at ", f.line, ": ", flat(f.what)); end
    end
    println("---- with unions")
    for v in B.check_unions(B.named_methods(M))
        println(rpad(string(v.method.name), 12), " line ", v.method.line, "  vars ", join(first.(v.vars), ","), "  open ", join(v.open, ","), B.takes_unions(v) ? "" : "   ONE: " * flat(B.one_type_line(v)))
    end
end
