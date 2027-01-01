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
function mod(src)
    r = try Core.eval(Main, Meta.parse(src)); "passes the check" catch e; "REFUSED " * errline(e) end
    println("   module ", rpad(first(split(src, '\n'))[8:end], 44), " => ", r); flush(stdout)
end
