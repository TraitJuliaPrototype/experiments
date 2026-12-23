# w352b (E-749, finding 392), one task: a type used before its `@implement` fails; an operation of its own is then called
# directly, which compiles it with its use of the set left to dispatch; then the declaration. Rule: 7 from then on.
# `late.jl`: E1 without the direct call, E2 with it, E3 with it and two further declarations (new worlds) before the use.
using TraitWorld
using RP: run1
@trait Early begin
    eop(x::Early)::Int
end
help(x::Early) = 7
evia(x::Early) = eop(x)
sh(r) = first(r, 60)
for k in 1:3
    E = Symbol(:E, k)
    Core.eval(Main, :(struct $E{P} <: Early; x::P; end; eop(e::$E) = help(e)))
    x = Core.eval(Main, :($E(1)))
    a = Base.invokelatest(run1, evia, x)
    b = k > 1 ? Base.invokelatest(run1, eop, x) : "-"
    Core.eval(Main, :(@implement Early $E{P} where {P}))
    k == 3 && Core.eval(Main, :(zz1() = 1; zz2() = 2))
    c = [Base.invokelatest(run1, evia, x) for _ in 1:3]
    println("late: E", k, ": before: ", sh(a), " | ", sh(b), " | after: ", join(map(sh, c), " | "), " | eop infers ", Base.invokelatest(Base.return_types, eop, (typeof(x),)))
end
