# speed.jl : a promoted operation against the one `@implement` writes, at one number: values and time (minimum of 30).
using TraitWorld, Random; TraitWorld.report_pirates!(false)
mk(M, sup, rule) = include_string(Main, """module $M; using TraitWorld
    struct S{V <: AbstractFloat} <: $sup; v::V; end; S{V}(s::S{V}) where {V <: AbstractFloat} = s
    for g in (:+, :-, :*, :/); @eval Base.\$g(a::S{V}, b::S{V}) where {V <: AbstractFloat} = S{V}(\$g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.\$g(a::S{V}, b::S{V}) where {V <: AbstractFloat} = \$g(a.v, b.v)::Bool; end
    Base.hash(a::S, h::UInt) = hash(a.v, h); Base.zero(::Type{S{V}}) where {V <: AbstractFloat} = S{V}(zero(V)); Base.zero(::S{V}) where {V <: AbstractFloat} = S{V}(zero(V)); Base.one(::S{V}) where {V <: AbstractFloat} = S{V}(one(V)); Base.isnan(a::S) = isnan(a.v)
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.\$g(a::S{V}) where {V <: AbstractFloat} = S{V}(\$g(a.v)); end
    Base.oftype(::S{V}, x::Int) where {V <: AbstractFloat} = S{V}(V(x)); Base.oftype(::S{V}, x::Float64) where {V <: AbstractFloat} = S{V}(V(x))
    $(rule ? "Base.promote_rule(::Type{S{V}}, ::Type{Int}) where {V <: AbstractFloat} = S{V}; Base.convert(::Type{S{V}}, n::Int) where {V <: AbstractFloat} = S{V}(V(n)); Base.float(a::S) = a" : "")
    end""")
Random.seed!(1); mk(:P, "AbstractFloat", true); mk(:Q, "AbstractFloat", true); Core.eval(Q, :(@implement FloatLike S{V} where {V <: AbstractFloat}))
ops = [("x / 3", x -> x / 3), ("x ^ 7", x -> x^7), ("x ^ 30", x -> (n = Ref(30)[]; x^n)), ("inv(x)", inv), ("max(x, x')", x -> max(x, x + one(x))), ("abs2(x)", abs2), ("hypot(x, 1)", x -> hypot(x, one(x))), ("sign", sign)]
best(f, xs) = minimum(@elapsed(foreach(_ -> sum(x -> f(x).v, xs), 1:20)) for _ in 1:30) / 20 / length(xs) * 1e9
xs = 2 .* rand(10^4)
function run()
    P1, Q1 = Main.P.S.(xs), Main.Q.S.(xs)
    for (n, f) in ops
        d = try maximum(abs(Float64(f(big(x))) - f(a).v) / eps(f(a).v) for (x, a) in zip(xs, P1)) catch; NaN end; q = maximum(abs(Float64(f(big(x))) - f(a).v) / eps(f(a).v) for (x, a) in zip(xs, Q1))
        println(rpad(n, 12), " plain ", try round(best(f, P1); digits = 2) catch e; nameof(typeof(e)) end, " ns, ", round(d; digits = 2), " ulp;  member ", round(best(f, Q1); digits = 2), " ns, ", round(q; digits = 2), " ulp;  Float64 ", round(best(x -> (v = x, y = f(x)).y |> y -> (v = y,), xs); digits = 2), " ns")
    end
end
Base.invokelatest(run)
