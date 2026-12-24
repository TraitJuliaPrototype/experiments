# rule.jl : the rule's own clauses at Base's members and at small ones: 1 (what is written is the operation's meaning), and the laws' reach.
using TraitWorld
println("-- `a < n` as the rule and the law say it, `a < oftype(a, n)`, against what the members do")
for a in (16777216f0, Float16(2048), 9007199254740992.0, big(9007199254740992.0)), n in (16777217, 2049, 9007199254740993), f in (<, <=)
    b = try oftype(a, n) catch; continue end
    x, y = f(a, n), f(a, b); x == y || println("  ", typeof(a), "(", a, ") ", f, " ", n, " is ", x, "; beside oftype(a, n) it is ", y)
    x, y = f(n, a), f(b, a); x == y || println("  ", n, " ", f, " ", typeof(a), "(", a, ") is ", x, "; beside oftype(a, n) it is ", y)
end
println("-- the same for an integer beside an `Int` that is no value of its type")
for (a, n) in ((Int8(5), 1000), (UInt8(5), -1)), f in (<, <=); println("  ", typeof(a), "(", a, ") ", f, " ", n, " is ", f(a, n), "; isless(a, oftype(a, n)) ", try isless(a, oftype(a, n)) catch e; "raises $(nameof(typeof(e)))" end); end
module Small; using TraitWorld
    struct I8; v::Int8; end                 # an integer of a package's, no promotion: the operations beside an `Int` are written
    for g in (:+, :-, :*); @eval Base.$g(a::I8, b::I8) = I8($g(a.v, b.v)); end
    for g in (:(==), :isequal, :isless, :<=); @eval Base.$g(a::I8, b::I8) = $g(a.v, b.v); end
    Base.hash(a::I8, h::UInt) = hash(a.v, h); Base.Int(a::I8) = Int(a.v); Base.zero(::Type{I8}) = I8(0); Base.zero(::I8) = I8(0); Base.one(::I8) = I8(1); Base.oftype(::I8, n::Int) = I8(Int8(n))
    @implement IntegerLike I8
    struct F; v::Float64; end               # a float of a package's, no promotion and no supertype
    for g in (:+, :-, :*, :/); @eval Base.$g(a::F, b::F) = F($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::F, b::F) = $g(a.v, b.v); end
    Base.hash(a::F, h::UInt) = hash(a.v, h); Base.zero(::Type{F}) = F(0.0); Base.zero(::F) = F(0.0); Base.one(::F) = F(1.0); Base.isnan(a::F) = isnan(a.v)
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::F) = F($g(a.v)); end
    Base.oftype(::F, x::Int) = F(x); Base.oftype(::F, x::Float64) = F(x)
    @implement FloatLike F
end
const F, I8 = Small.F, Small.I8
at(f, a...) = try string(Base.invokelatest(f, a...)) catch e; string("raises ", nameof(typeof(e))) end
println("-- at a bound: one body, two members")
isbig(n::T) where {T <: IntegerLike} = 1000 < n
println("  1000 < n at Int8(5): ", at(isbig, Int8(5)), "; at a package's I8(5): ", at(isbig, I8(5)))
lo(a::T) where {T <: FloatLike} = min(a, 0); println("  max(-0.0, 0.0): Float64 ", max(-0.0, 0.0), ", F ", at(max, F(-0.0), F(0.0)), ";  min(0.0, -0.0): Float64 ", min(0.0, -0.0), ", F ", at(min, F(0.0), F(-0.0)))
println("  x ^ typemin(Int): Float64 ", 2.0^typemin(Int), ", F ", at(^, F(2.0), typemin(Int)), ";  x ^ -1 at BigFloat ", at(^, big(2.0), -1))
println("  max(1, x): ", at(max, 1, F(2.0)), " beside max(x, 1): ", at(max, F(2.0), 1), ";  clamp(x, 0, 1): ", at(clamp, F(2.0), 0, 1), "; x == 1 at F(1.0): ", at(==, F(1.0), 1), "; F(1.0) <= 1: ", at(<=, F(1.0), 1), "; iszero: ", at(iszero, F(0.0)), ";  x + 0.5: ", at(+, F(1.0), 0.5))
println("  hypot: over ", let w = 0.0, r = Float64[]; using Random; Random.seed!(1); for _ in 1:10^6; x, y = randn(), randn(); e = abs(hypot(F(x), F(y)).v - Float64(hypot(big(x), big(y)))) / eps(hypot(x, y)); w = max(w, e); push!(r, abs(hypot(x, y) - Float64(hypot(big(x), big(y)))) / eps(hypot(x, y))); end; string("10^6 pairs, largest error ", round(w; digits = 2), " ulp; Base's ", round(maximum(r); digits = 2)); end)
println("  hypot(5e-324, 5e-324): Float64 ", hypot(5e-324, 5e-324), ", F ", at(hypot, F(5e-324), F(5e-324)), "; hypot(1.7e308, 1e308): ", hypot(1.7e308, 1e308), ", ", at(hypot, F(1.7e308), F(1e308)))
println("  laws: F ", check_laws(FloatLike, F.([0.0, -0.0, 1.0, -2.5, Inf, NaN])), "; I8 ", check_laws(IntegerLike, I8.([0, 1, -3, 127, -128])))
println("  laws at Float32(16777216): ", check_laws(FloatLike, [16777216f0]))
