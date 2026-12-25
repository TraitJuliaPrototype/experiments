# sweep.jl late|first <case numbers...>: each case in a module of its own. late: ask, define, ask again. first: define, then ask once.
# Prints "<case>|<mode>|<answer>" (an answer: the value, or the error's type). sweep.py runs it and compares the two orders.
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
include("cases.jl"); const CS = allcases()
order = ARGS[1]
for a in ARGS[2:end]
    i = parse(Int, a); c = CS[i]; m = Module(Symbol(:S, i)); Core.eval(m, :(using TraitWorld; eval(x) = Core.eval(@__MODULE__, x)))
    ev(s) = Core.eval(m, Meta.parseall(s)); out(k, r) = (println(i, "|", k, "|", r); flush(stdout)); println(i, "|start|"); flush(stdout)
    try
        ev(TYPES); foreach(ev, c.pre)
        order == "first" && ev(c.def)
        Core.eval(m, :(const BODY = $(c.body))); ev(callers(c))
        if order == "late"
            for (k, s) in OLDASKS; out("before " * k, ev(s)); end
            for (k, s) in OLDASKS; ev(s); end       # once more: the dispatch caches are filled
            ev(c.def)
        end
        for (k, s) in [OLDASKS; NEWASKS]; out(k, ev(s)); end
        out("end", "")
    catch e; out("DECL", first(replace(sprint(showerror, e), '\n' => ' '), 160)) end
end
