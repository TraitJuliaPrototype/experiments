# The two errors on their own: julia min.jl <enzyme|mooncake> <callable|box>
using TraitWorld
module M
using TraitWorld
@trait_module
@trait Model begin
    rate(m::Model, u::Float64)::Float64
end
struct Decay; k::Float64; end
struct Other; k::Float64; end

@implement Model Decay begin
    rate(m, u) = -m.k * u
end
@implement Model Other begin
    rate(m, u) = m.k
end
end
@noinline apply(f, x) = f(x)
@noinline rateof(m, u) = M.rate(m, u)
throughcall(k) = apply(Dynamic{Callable{Tuple{Float64}, Float64}}(u -> -k * u), 3.0)     # d/dk = -3
throughbox(k) = rateof(Dynamic{M.Model}(M.Decay(k)), 3.0)                               # d/dk = -3
f = ARGS[2] == "callable" ? throughcall : throughbox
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
    println("ERROR ", join(Iterators.take(split(Base.invokelatest(sprint, showerror, e), '\n'), 12), " / "))
end
