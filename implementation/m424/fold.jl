# m424 (E-796): questions a function asks while it asserts `:foldable` and hides them from inference. The fifth is a hidden dispatch: stale, as in plain Julia after a new method.   fold.jl
using TraitWorld
@trait Q
struct HT end
struct Foo{T<:Q} end
const B = Base.inferencebarrier
Base.@assume_effects :foldable h1(x) = B(x) isa Q
Base.@assume_effects :foldable h2(x) = (B(x)::Q; true)
Base.@assume_effects :foldable h3(x) = B(Foo){B(typeof(x))}
Base.@assume_effects :foldable h4(x) = (r = 0; for y in Any[x, 1]; y isa Q && (r += 1); end; r)
kk(x) = 1; kk(x::Q) = 2
Base.@assume_effects :foldable h5(x) = B(kk)(x)
fs = [() -> h1(HT()), () -> h2(HT()), () -> h3(HT()), () -> h4(HT()), () -> h5(HT())]
t(f) = try f() catch e; nameof(typeof(e)) end
row(p) = println(rpad(p, 8), join(map(f -> Base.invokelatest(t, f), fs), " | "))
row("none"); row("none"); @implement Q HT; row("member"); delete_membership(Q, HT); row("ended"); @implement Q HT; row("again")
