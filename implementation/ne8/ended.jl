# ne8: why a loaded package's kept entries do not hold in this process (each part of the rule), the package's name given.
#     julia --project=<env> ended.jl <package> [statement to run after the load]
using TraitWorld
const B = TraitWorld.Bounds
name = ARGS[1]
@eval using $(Symbol(name))
length(ARGS) > 1 && include_string(Main, ARGS[2])
P = getglobal(Main, Symbol(name))
K = B.kept_of(P)
w = Base.get_world_counter()
for e in K.entries
    println("entry ", e.method.name, " sure ", e.sure, "; on ", e.on, "; ", length(e.lookups), " lookups, ", length(e.code), " code, ", length(e.bindings), " bindings; read ", length(e.read), "; residuals ", e.residuals)
    for i in e.lookups
        k = K.lookups[i]; a = B.lookup_answer(B.lookup(k.sig, B.KEPT_LIMIT, w; couldmode = k.could))
        ok = B.same_answer(k.answer, a)
        ("-v" in ARGS || !ok) && println("  lookup ", k.sig, " could ", k.could, " ", ok ? "same" : "DIFFERS:\n    kept $(k.answer)\n    now  $a")
    end
    for i in e.code; c = K.code[i]; ("-v" in ARGS || c.max_world != typemax(UInt)) && println("  code ", Base.Compiler.get_ci_mi(c), " max_world ", c.max_world); end
end
