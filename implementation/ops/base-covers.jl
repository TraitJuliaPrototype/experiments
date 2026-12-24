# base-covers.jl : what Base's own methods give for an operation at a number type of a package's that defines + - * / zero one == < <= isless abs sqrt eps typemax isnan only.
# Q: under Real, with a promotion with Int and Float64; W: no Number; P: under Real, no promotion.
struct Q <: Real; v::Float64; end
struct W; v::Float64; end
struct P <: Real; v::Float64; end
for X in (:Q, :W, :P)
    for f in (:+, :-, :*, :/); @eval Base.$f(a::$X, b::$X) = $X($f(a.v, b.v)); end
    for f in (:(==), :<, :<=, :isless, :isequal); @eval Base.$f(a::$X, b::$X) = $f(a.v, b.v); end
    for f in (:zero, :one); @eval Base.$f(::Type{$X}) = $X($f(Float64)); @eval Base.$f(::$X) = $X($f(Float64)); end
    for f in (:abs, :sqrt, :eps, :typemax); @eval Base.$f(a::$X) = $X($f(a.v)); end
    @eval Base.isnan(a::$X) = isnan(a.v); @eval Base.oftype(::$X, x::Union{Int,Float64}) = $X(x)
end
Base.promote_rule(::Type{Q}, ::Type{<:Union{Int,Float64}}) = Q
Base.convert(::Type{Q}, x::Union{Int,Float64}) = Q(x)
for (n, f) in ("-x" => x -> -x, "iszero" => iszero, "isone" => isone, "inv" => inv, "sign" => sign, "signbit" => signbit, "isfinite" => isfinite, "isinf" => isinf, "isinteger" => isinteger, "hypot" => x -> hypot(x, x), "x/3" => x -> x / 3, "3x" => x -> 3x, "x*3" => x -> x * 3,
        "x+3" => x -> x + 3, "1-x" => x -> 1 - x, "x-1" => x -> x - 1, "x<0" => x -> x < 0, "0<x" => x -> 0 < x, "x==0" => x -> x == 0, "x<=1" => x -> x <= 1, "x<0.5" => x -> x < 0.5, "0.5x" => x -> 0.5x, "max(x,0)" => x -> max(x, 0), "max(x,x)" => x -> max(x, x), "clamp(x,0,1)" => x -> clamp(x, 0, 1),
        "one(T)" => x -> one(typeof(x)), "oneunit(T)" => x -> oneunit(typeof(x)), "eps(T)" => x -> eps(typeof(x)), "typemax(T)" => x -> typemax(typeof(x)), "typemin(x)" => typemin, "x^3" => x -> x^3, "abs2" => abs2, "copysign" => x -> copysign(x, x), "muladd" => x -> muladd(x, x, x), "floor" => floor, "floor(Int,x)" => x -> floor(Int, x),
        "exp" => exp, "log" => log, "sin" => sin, "tanh" => tanh, "float" => float, "real" => real, "isapprox" => x -> isapprox(x, x))
    r = map((Q, W, P)) do T
        v = try Base.invokelatest(f, T(2.0)) catch e; e end
        i = Base.infer_return_type(f, Tuple{T}); string(v isa Exception ? string(nameof(typeof(v))) : v, i === typeof(v) ? "" : " [$i]")
    end
    println("COVER\t", rpad(n, 14), "\tpromotes: ", r[1], "\tno Number: ", r[2], "\tno promotion: ", r[3])
end
