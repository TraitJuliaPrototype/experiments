# Helpers: `mod` evaluates a module and prints whether its package check refuses it; `tr` runs a call and prints its value or its error.
using TraitWorld
function errline(e)
    while e isa LoadError; e = e.error; end
    string(nameof(typeof(e)), ": ", first(replace(sprint(showerror, e), "\n" => " | "), 330))
end
function tr(label, f)
    r = try repr(Base.invokelatest(f)) catch e; "RAISES " * errline(e) end
    println("   run    ", rpad(label, 44), " => ", r); flush(stdout)
end
# The package check reads a module's entries only: what it exports, and the methods it adds to others' functions. So `mod` also
# has every method of the module read, and prints how many: a module that exports nothing passes its check unread.
function mod(src)
    M = nothing
    r = try M = Core.eval(Main, Meta.parse(src)); "passes the check" catch e; "REFUSED " * errline(e) end
    println("   module ", rpad(first(split(src, '\n'))[8:end], 44), " => ", r); flush(stdout)
    M isa Module && Base.invokelatest(readall, M, split(src, '\n'))
end
function readall(M, lines)
    ms = Method[]
    Base.visit(m -> (m isa Method && m.module === M && !TraitWorld._is_machinery(m) && m.line > 0 && !occursin("@trait ", lines[m.line]) && push!(ms, m); nothing), Core.methodtable)
    sort!(ms; by = m -> m.line)
    entries = length(TraitWorld.Bounds.bounds_entries(M))
    vs = TraitWorld.Bounds.check_bounds(M; ms).verdicts
    bad = filter(v -> v.verdict !== :pass, vs)
    println("          ", entries, " entries; every method read: ", length(vs), ", refused ", length(bad)); flush(stdout)
    for v in bad, f in v.faults; println("            ", v.method.name, " (line ", v.method.line, ") ", v.verdict, ": ", f.kind, ": ", first(string(f.what), 300)); end
end
