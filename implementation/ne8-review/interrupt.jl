# ne8-review (E-765): a check interrupted while a kept entry is checked again. An `InterruptException` is raised where the
# re-check starts (the library's `Kept()` is made to throw at its AT-th call); the next check of the session is asked.
using TraitWorld, RDep, RC2, RC3c
const B = TraitWorld.Bounds
down(n) = try include_string(Main, "module D$n\nusing TraitWorld, RC3c\n@enforce_fully_typed @trait_module\nexport d\nd(x::Int)::Int = t(x)\nend"); "ACCEPTED"
    catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 200) end
@eval RDep low(x::Int) = "s"
const N = Ref(0); const AT = parse(Int, ARGS[1])           # (the package whose re-check is interrupted: 1 RDep, 2 RC2; 0 none)
@eval B Kept() = ($N[] += 1) == $AT ? throw(InterruptException()) : Kept(true, KeptEntry[], KeptLookup[], Core.CodeInstance[], [], IdDict{Any,Any}())
println("RDep.low replaced; the check interrupted: ", down(1))
println("the next check: ", down(2), "; RDep passed: ", B.passed(RDep), ", RC2 passed: ", B.passed(RC2), ", RC3c passed: ", B.passed(RC3c), ", entries of RC2 kept: ", length(B.KEPT[RC2].entries))
println("run: ", try Base.invokelatest(RC3c.t, 10) catch e; first(sprint(showerror, e), 80) end)
