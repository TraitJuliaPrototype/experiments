# strings.jl: is `t["conc"]` typed (no: a string constant is not carried into the call), and what does the prompt show for a plot in its box?
using TraitWorld, TraitTables, TraitMakie, InteractiveUtils
t = Table{@NamedTuple{a::String, b::Int}}(["a", "b"], Column[["x"], [1]])
f(t) = t["b"]
g(t) = t[:b]
println(Base.return_types(f, Tuple{typeof(t)}), " ", Base.return_types(g, Tuple{typeof(t)}))
sy(s::String) = Symbol(s)
Base.@assume_effects :foldable sy2(name::String) = Symbol(name)
println(Base.return_types(() -> Val(sy2("b")), Tuple{}))
h() = Val(sy2(String("b"))); println(Base.return_types(h, Tuple{}))
Base.@constprop :aggressive @inline ind(t::Table, name::String) = getproperty(t, sy2(name))
k(t) = ind(t, "b"); println(Base.return_types(k, Tuple{typeof(t)}))
x = hist([1.0, 2.0]).axes[1].plots[1]
println(typeof(x), " | ", sprint(show, x), " | ", sprint(show, MIME"text/plain"(), x))
p = lines!(lines([1.0], [1.0]), [1.0, 2.0], [1.0, 2.0]); println(typeof(p), " | ", sprint(show, p))
