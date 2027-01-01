# The plain analogue on v1.13.2 of the code at a box: a call through a function pointer the program computes.
using Libdl
const P = Ref(dlsym(dlopen(Base.Math.libm), :cos))
@noinline through(p, x) = ccall(p, Float64, (Float64,), x)
f(k) = through(P[], k * 3.0)                                                              # d/dk = -3 sin(3k)
println("primal ", f(0.7))
try
    if ARGS[1] == "enzyme"
        Core.eval(Main, :(import Enzyme))
        println("gradient ", Base.invokelatest(() -> Main.Enzyme.gradient(Main.Enzyme.Reverse, Main.Enzyme.Const(f), 0.7)[1]))
    else
        Core.eval(Main, :(import Mooncake))
        println("gradient ", Base.invokelatest() do
            c = Main.Mooncake.prepare_gradient_cache(f, 0.7)
            Main.Mooncake.value_and_gradient!!(c, f, 0.7)[2][2]
        end)
    end
catch e
    println("ERROR ", join(Iterators.take(split(Base.invokelatest(sprint, showerror, e), '\n'), 8), " / "))
end
