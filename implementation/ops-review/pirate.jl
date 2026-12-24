# pirate.jl : a plain package's number (pkgs/NumBare, NumBareR), declared a member by a module that owns neither it nor the trait: what plain code of a third module gets before and after.
using TraitWorld; import NumBare, NumBareR
module Plain; import ..NumBare, ..NumBareR; lowest(xs) = foldl(min, xs); highest(xs) = foldl(max, xs); any_below(x, n) = try x < n catch e; nameof(typeof(e)) end; end
show1(x) = hasfield(typeof(x), :v) ? "W($(x.v))" : repr(x)
for M in (NumBare, NumBareR); W = M.W
    say() = println("   lowest([1, NaN, 2]) = ", show1(Plain.lowest(W.([1.0, NaN, 2.0]))), "; highest([-0.0, 0.0]) = ", show1(Plain.highest(W.([-0.0, 0.0]))), "; sign(Inf) = ", try show1(sign(W(Inf))) catch e; nameof(typeof(e)) end, "; W(1) < 2: ", Plain.any_below(W(1.0), 2), "; W == 1: ", try W(1.0) == 1 catch e; nameof(typeof(e)) end)
    println(M, " before"); Base.invokelatest(say); Core.eval(Main, :(@implement FloatLike $W)); println(M, " after"); Base.invokelatest(say)
end
