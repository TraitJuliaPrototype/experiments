# E-942 (b): what packages loaded together print, and what a package's own build says. pkgs/: NPOwner has the trait and the
# function, NPUnion a method at a union, NPNumber the methods that hide its parts, NPMember a membership, NPWhole a pair of its own,
# NPBoth a method written with NPUnion loaded.
#     julia loads.jl <package>...        each loaded in turn; what each prints is under its name
for p in ARGS
    println("== using ", p); flush(stdout)
    try Core.eval(Main, :(using $(Symbol(p)))) catch e; println("   refused: ", first(split(sprint(showerror, e), "\n"))) end
    flush(stderr)
end
if isdefined(Main, :NPOwner)
    q(a...) = try string(Base.invokelatest(NPOwner.area, a...)) catch e; string(typeof(e)) end
    println("area(1) ", q(1), ", area(Ring(), 1) ", q(NPOwner.Ring(), 1))
end
