# finding 1011: a method deleted from code that runs in an older world (a loop at top level, a function): the deletion's walk asks the memberships in that world, not in the newest, and leaves code valid.
# project TraitWorld; prints one row for each world the deletion is called in; wanted: 7, new code 7
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error)
t(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
function row(newest, set, mems)
    M = Module(); ev(s) = Core.eval(M, Meta.parseall(s)); get_(n) = Base.invokelatest(getglobal, M, n)
    ev("using TraitWorld; struct FX{P}; x::P; end; @trait Other; @trait Grow; @trait Sub <: Grow; op(w::FX, y) = 7; op(w::$set, y::Int) = 28; $(join("@implement " .* mems, "; ")); f() = op(FX(3), 1)"); a = t(get_(:f))
    m = argmax(m -> m.primary_world, collect(Base.invokelatest(methods, get_(:op)))); newest ? Base.invokelatest(Base.delete_method, m) : Base.delete_method(m)
    b = t(get_(:f)); ev("n() = op(FX(3), 1)"); println(rpad("$set, $(join(mems, ", ")): ", 44), newest ? "deleted in the newest world: " : "deleted in an older world:   ", a, " then ", b, ", new code ", t(get_(:n)), b == 7 ? "" : "   STALE")
end
for newest in (true, false), (set, mems) in (("Sub", ["Sub FX{Int}"]), ("All{Sub,Other}", ["Sub FX{Int}", "Other FX{Int}"]), ("Other", ["Grow FX{Int}", "Other Grow"]), ("All{Sub,Other}", ["Sub FX{Int}", "Other Grow"])); row(newest, set, mems); end
