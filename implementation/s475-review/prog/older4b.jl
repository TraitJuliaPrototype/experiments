# seed 5807, its own methods: which part of them leaves the caller a MethodError
using TraitWorld
at(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
ev(s) = Core.eval(Main, Meta.parse(s))
vs = ["as found" => ["(x1::Z, x2::Q, @nospecialize(x3::P)) = 1", "(@nospecialize(x1::Type{Int}), x2::T, x3::P) where {T<:Union{Q,A2}} = 2"],
  "first alone" => ["(x1::Z, x2::Q, @nospecialize(x3::P)) = 1"], "specialized" => ["(x1::Z, x2::Q, x3::P) = 1", "(x1::Type{Int}, x2::T, x3::P) where {T<:Union{Q,A2}} = 2"],
  "no variable" => ["(x1::Z, x2::Q, x3::P) = 1", "(x1::Type{Int}, x2::Union{Q,A2}, x3::P) = 2"], "second Q" => ["(x1::Z, x2::Q, x3::P) = 1", "(x1::Type{Int}, x2::Q, x3::P) = 2"], "second Int" => ["(x1::Z, x2::Q, x3::P) = 1", "(x1::Int, x2::Q, x3::P) = 2"],
  "two places" => ["(x1::Z, x3::P) = 1", "(x1::Int, x3::P) = 2"], "two places, Type" => ["(x1::Z, x3::P) = 1", "(x1::Type{Int}, x3::P) = 2"]]
for (i, (n, ms)) in enumerate(vs), warm in 0:3
    k = "$i$warm"; r(s) = replace(s, r"\b(Z|P|Q|M|J)\b" => x -> x * k)
    ev("@trait P$k"); ev("@trait Q$k"); ev("@trait Z$k"); isdefined(Main, :A2) || (ev("struct A2 end"); ev("struct A3 end")); ev("struct M$k end"); ev("struct J$k end"); ev("@implement Q$k A3"); ev("@implement Q$k A2")
    ev("@implement P$k Z$k"); ev("@implement Z$k M$k"); for m in ms; ev("F$k" * r(m)); end
    a = i >= 7 ? Any[ev("M$k()"), ev("J$k()")] : Any[ev("M$k()"), ev("A3()"), ev("J$k()")]; F = ev("F$k"); S = ev("S$k(x...) = F$k(x...)"); W = ev(i >= 7 ? "W$k(a, b) = F$k(a[], b[])" : "W$k(a, b, c) = F$k(a[], b[], c[])"); T = ev(i >= 7 ? "T$k(a, b) = F$k(a, b)" : "T$k(a, b, c) = F$k(a, b, c)")
    rf = [Ref{Any}(x) for x in a]; aa = i >= 7 ? Any[a[1], a[1]] : Any[a[1], a[2], a[1]]
    warm & 1 == 1 && at(F, aa...); warm & 2 == 2 && (at(W, rf...); at(T, aa...))
    b = (at(T, a...), at(S, a...), at(F, a...)); ev("@implement Z$k J$k")
    warm & 1 == 1 && at(F, a[end], a[2:end]...)
    c = (at(W, rf...), at(F, a...), at(T, a...), at(S, a...)); println(rpad(n, 18), warm, " ", b, " ", c, allequal(c) ? "" : "   STALE")
end
