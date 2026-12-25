# images.jl <order> <group> <case numbers...>: the cases of one group with their packages (genpk.jl), one order of events per process.
#   s-l   A, callers in the session asked, then L is loaded:   the session's callers, A's callers
#   a-s   A and U, then the definitions in the session:        A's and U's callers
#   u-l   A, U, then L:                                        A's and U's callers
#   l-u   A, L, then U:                                        U's callers, A's callers, new callers in the session
#   first A, the definitions in the session, then new callers in the session: the answers wanted
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); include("cases.jl"); const CS = allcases()
order, k = ARGS[1], ARGS[2]; ids = parse.(Int, ARGS[3:end]); const IMP = readlines(joinpath(ENV["PKD"], "imports.txt"))
load(p) = Core.eval(Main, Meta.parse("using $p$k"))
load("EA"); order in ("a-s", "u-l") && load("EU"); order == "u-l" && load("EL"); order == "l-u" && (load("EL"); load("EU"))
mods = Dict{Int,Module}()
function sess(i)
    m = Module(Symbol(:S, i)); Core.eval(m, :(using TraitWorld; eval(x) = Core.eval(@__MODULE__, x))); Core.eval(m, Meta.parse("import Main.EA$k.C$i: $(IMP[i])"))
    Core.eval(m, :(const BODY = $(CS[i].body))); mods[i] = m
end
ev(m, s) = Core.eval(m, Meta.parseall(s)); of(p, i) = getglobal(Base.invokelatest(getglobal, Main, Symbol(p, k)), Symbol(:C, i))
foreach(sess, ids)
out(i, w, r) = (println(i, "|", w, "|", r); flush(stdout))
callersin(i) = ev(mods[i], callers(CS[i]))
if order == "s-l"
    for i in ids; callersin(i); for (_, s) in OLDASKS; ev(mods[i], s); ev(mods[i], s); end; end
    load("EL")
end
for i in ids
    out(i, "start", "")
    try
        order in ("a-s", "first") && ev(mods[i], CS[i].def)
        order in ("l-u", "first") && callersin(i)
        order in ("s-l", "l-u", "first") && for (w, s) in [OLDASKS; NEWASKS]; out(i, "session " * w, ev(mods[i], s)); end
        order in ("a-s", "u-l", "l-u") && for (w, s) in OLDASKS; out(i, "U " * w, ev(of("EU", i), s)); end
        order != "first" && for (w, s) in OLDASKS; out(i, "A " * w, ev(of("EA", i), s)); end
        out(i, "end", "")
    catch e; out(i, "DECL", first(replace(sprint(showerror, e), '\n' => ' '), 160)) end
end
