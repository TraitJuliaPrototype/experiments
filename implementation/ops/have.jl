# have.jl : for each operation and each present member of a set, what it returns: `Self`, another type, or no method (or a raise). The value is asked, at 3 samples, and inference.
#     one.sh have.jl base
const INTS = Any[Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, BigInt]
const FLTS = Any[Float16, Float32, Float64, BigFloat]
const RATS = Any[Rational{Int}, Rational{BigInt}]
const CPXS = Any[Complex{Int}, Complex{Float32}, Complex{Float64}, Complex{BigFloat}, Complex{Rational{Int}}]
const S = Any         # stands for Self
ops = Any[
  ("x / n::Int", (x, n) -> x / n, (S, 3)), ("x * n::Int", (x, n) -> x * n, (S, 3)), ("n::Int * x", (x, n) -> n * x, (S, 3)), ("x + n::Int", (x, n) -> x + n, (S, 3)),
  ("n::Int + x", (x, n) -> n + x, (S, 3)), ("x - n::Int", (x, n) -> x - n, (S, 1)), ("n::Int - x", (x, n) -> n - x, (S, 100)), ("n::Int / x", (x, n) -> n / x, (S, 3)),
  ("x * a::Float64", (x, a) -> x * a, (S, 0.5)), ("x + a::Float64", (x, a) -> x + a, (S, 0.5)), ("x / a::Float64", (x, a) -> x / a, (S, 0.5)),
  ("x < n::Int", (x, n) -> x < n, (S, 3)), ("n::Int < x", (x, n) -> n < x, (S, 3)), ("x <= n::Int", (x, n) -> x <= n, (S, 3)), ("x == n::Int", (x, n) -> x == n, (S, 3)),
  ("x < a::Float64", (x, a) -> x < a, (S, 0.5)), ("x == a::Float64", (x, a) -> x == a, (S, 0.5)),
  ("x < y", (x, y) -> x < y, (S, S)), ("x / y", (x, y) -> x / y, (S, S)), ("div(x, y)", (x, y) -> div(x, y), (S, S)), ("rem(x, y)", (x, y) -> rem(x, y), (S, S)), ("mod(x, y)", (x, y) -> mod(x, y), (S, S)),
  ("x % n::Int", (x, n) -> x % n, (S, 3)), ("gcd(x, y)", (x, y) -> gcd(x, y), (S, S)), ("x & y", (x, y) -> x & y, (S, S)), ("x >> 1", (x, n) -> x >> n, (S, 1)),
  ("hypot(x, y)", (x, y) -> hypot(x, y), (S, S)), ("copysign(x, y)", (x, y) -> copysign(x, y), (S, S)), ("max(x, y)", (x, y) -> max(x, y), (S, S)), ("atan(x, y)", (x, y) -> atan(x, y), (S, S)),
  ("muladd(x, y, z)", (x, y, z) -> muladd(x, y, z), (S, S, S)), ("x ^ n::Int", (x, n) -> x ^ n, (S, 3)), ("x ^ y", (x, y) -> x ^ y, (S, S)), ("oftype(x, 0.5)", (x, a) -> oftype(x, a), (S, 1.0)),
  ("isapprox(x, y)", (x, y) -> isapprox(x, y), (S, S)), ("round(Int, x)", x -> round(Int, x), (S,)), ("floor(Int, x)", x -> floor(Int, x), (S,)), ("Int(x)", x -> Int(x), (S,)), ("Float64(x)", x -> Float64(x), (S,))]
for f in (-, iszero, isone, inv, sign, signbit, abs, abs2, isfinite, isinf, isnan, isinteger, eps, typemin, typemax, float, real, conj, sqrt, cbrt, exp, exp2, exp10, expm1, log, log2, log10, log1p, sin, cos, tan, asin, acos, atan,
          sinh, cosh, tanh, floor, ceil, round, trunc, iseven, isodd, zero, one, oneunit, nextfloat, floatmin, floatmax, adjoint)
    push!(ops, (string(f, "(x)"), f, (S,)))
end
for f in (zero, one, oneunit, eps, typemin, typemax, floatmin, floatmax, float); push!(ops, (string(f, "(T)"), x -> f(typeof(x)), (S,))); end
samples(T) = T <: Complex ? Any[T(1), T(2, 1), T(0, 1)] : T <: Rational ? Any[T(1), T(1, 2), T(5, 3)] : Any[T(1), T(2), T(5)]
nm(T, R) = R === T ? "Self" : string(R)
function ask(f, args, T)
    R = Set{Any}()
    for x in samples(T)
        v = try Base.invokelatest(f, (a === S ? x : a for a in args)...) catch e; push!(R, e isa MethodError ? "none" : e isa InexactError || e isa DomainError || e isa OverflowError ? "raises" : string(nameof(typeof(e)))); continue end
        push!(R, typeof(v))
    end
    "none" in R && return "none"
    ts = filter(r -> r isa Type, collect(R)); isempty(ts) && return "raises"
    inf = Base.infer_return_type(f, Tuple{(a === S ? T : typeof(a) for a in args)...})
    s = join(unique(nm.(Ref(T), ts)), "|"); return inf === only(unique(ts)) || length(ts) > 1 ? s : s * " (inferred " * string(inf) * ")"
end
for (set, Ts) in (("IntegerLike", INTS), ("FloatLike", FLTS), ("Rational", RATS), ("Complex", CPXS))
    for (n, f, args) in ops
        by = Dict{String,Vector{String}}()
        for T in Ts; push!(get!(() -> String[], by, ask(f, args, T)), string(T)); end
        println("OP\t", set, "\t", n, "\t", length(by) == 1 ? "all: " * first(keys(by)) : join(["$k: $(join(v, " "))" for (k, v) in sort(collect(by); by = x -> -length(x[2]))], "; "))
    end
end
