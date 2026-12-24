# eq.jl : `x == 0` at a bound. The number sets state `x < n::Int` and `x <= n::Int`, not `x == n::Int`: what does the check say, and what does the call give? (engine on)
using TraitWorld
module F1; using TraitWorld
    export F
    @enforce_fully_typed @trait_module
    struct F; v::Float64; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::F, b::F) = F($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::F, b::F) = $g(a.v, b.v); end
    Base.hash(a::F, h::UInt) = hash(a.v, h); Base.zero(::Type{F}) = F(0.0); Base.zero(::F) = F(0.0); Base.one(::F) = F(1.0); Base.one(::Type{F}) = F(1.0); Base.isnan(a::F) = isnan(a.v)
    Base.eps(::Type{F}) = F(eps(1.0)); Base.typemax(::Type{F}) = F(Inf)
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::F) = F($g(a.v)); end
    Base.oftype(::F, x::Int) = F(Float64(x)); Base.oftype(::F, x::Float64) = F(x)
    @implement FloatLike F
end
for (k, (n, X, R)) in enumerate((("x == 0", "FloatLike", "Bool"), ("0 == x", "FloatLike", "Bool"), ("x != 1", "FloatLike", "Bool"), ("x <= 0", "FloatLike", "Bool"), ("x == 0", "IntegerLike", "Bool"), ("max(1, x)", "FloatLike", "T"), ("clamp(x, 0, 1)", "FloatLike", "T")))
    M = "M$k"
    r = try include_string(Main, "module $M; using TraitWorld; @enforce_fully_typed @trait_module; export z; function z(x::T)::$R where {T <: $X}; $n; end; end"); "accepted" catch e; m = replace(sprint(showerror, e), "\n" => " "); "refused: " * first(m, 330) end
    say(z, x) = try string(z(x)) catch e; string(nameof(typeof(e))) end
    v = r == "accepted" ? Base.invokelatest(() -> (z = getglobal(getglobal(Main, Symbol(M)), :z); X == "IntegerLike" ? say(z, 0) : "at 0.0 $(say(z, 0.0)), at F(0.0) $(say(z, F1.F(0.0)));  at 1.0 $(say(z, 1.0)), at F(1.0) $(say(z, F1.F(1.0)))")) : ""
    println("== ", n, " at ", X, ": ", r, "  ", v)
end
