# boxes.jl : each operation of the list at the kept forms (`Dynamic`, `Compiled`) of a member and of Base's own, against the call at the object; the `Int` on either side.
using TraitWorld; import NumTrait, NumTraitR; TraitWorld.report_pirates!(false)
un1(x) = x isa Union{Dynamic, Compiled} ? getfield(x, :object) : x
ask(f, a...) = try repr(un1(Base.invokelatest(f, a...))) catch e; string("raises ", nameof(typeof(e))) end
two(f, a...) = try typeof(Base.invokelatest(f, a...)) catch; nothing end
bad = Dict{String,Vector{String}}(); n = 0
for (X, xs) in ((FloatLike, Any[1.5, -0.0, NaN, 2f0, big(3.0), Float16(2), NumTrait.W(2.5), NumTraitR.W(-2.5)]), (IntegerLike, Any[1, Int8(-3), 0x05, big(7)])), x in xs, K in (Dynamic{X}, Compiled{X})
    b = K(x)
    ops = X === FloatLike ? Any[(f, (b,), (x,)) for f in (-, inv, sign, isfinite, isinf, isnan, iszero, float, abs, abs2, sqrt, eps, typemax, zero, one)] : Any[(f, (b,), (x,)) for f in (-, abs, iszero, zero, one)]
    for k in (0, 3, -2), f in (X === FloatLike ? (+, -, *, /, <, <=, ==) : (+, -, *, <, <=, ==)); push!(ops, (f, (b, k), (x, k)), (f, (k, b), (k, x))); end
    X === FloatLike && for k in (0, 2, -1); push!(ops, (max, (b, k), (x, k)), (min, (b, k), (x, k)), (^, (b, k), (x, k)), (max, (k, b), (k, x))); end
    for f in (X === FloatLike ? (+, -, *, /, <, <=, max, min, hypot, ==, isless) : (+, -, *, <, <=, ==, isless)); push!(ops, (f, (b, K(x)), (x, x))); end
    X === FloatLike && x isa Base.IEEEFloat && for f in (exp, expm1, log1p, sin, cos, tanh); push!(ops, (f, (Dynamic{Elementary}(x),), (x,))); end
    for (f, a, o) in ops
        global n += 1; r, q = ask(f, a...), ask(f, o...)
        r == q || push!(get!(bad, string(f, "(", join((v isa Union{Dynamic, Compiled} ? "box" : "Int" for v in a), ", "), ")"), String[]), "$(nameof(K)){$(nameof(X))} of $(repr(x)) $(length(a) > 1 ? a[2] isa Int ? a[2] : a[1] isa Int ? a[1] : "" : ""): $r, the object $q")
    end
end
println(n, " calls, differing kinds ", length(bad)); for (k, v) in sort(collect(bad)); println("  ", k, "  ", length(v), ": ", join(first(v, 3), "  |  ")); end
