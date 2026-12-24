# Gate (finding 666; stage ops): what the number sets state. Every operation holds at Base's members as the operation that determines it says (the laws);
# no operation of a set is a method at the set (finding 678: such a method makes plain code at an abstract number rest on the set's members), so a trait declared
# under one ends no plain code; a member gets what it lacks at its own type and nothing it has; an operation at the type in `@trait`; `Comparable`'s members; and the
# engine: the plain idioms pass at `T <: FloatLike`, a `Float64` factor and `exp` are refused there.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n259_number_operations.jl
using TraitWorld, Test
const TW = TraitWorld
const SETS = (Additive, Arithmetic, Comparable, Bounded, IntegerLike, FloatLike)

@testset "the laws over Base's members" begin
    ints = Any[Int8(0), Int8(-3), typemax(Int8), typemin(Int8), Int16(7), Int32(-9), 0, 1, -7, typemax(Int), typemin(Int), UInt8(0), UInt8(200), UInt16(3), UInt32(3), typemax(UInt64), Int128(5), UInt128(5), big(0), big(10)^20, big(-3)]
    floats = Any[0.0, -0.0, 1.5, -2.25, Inf, -Inf, NaN, 5e-324, 1e300, 0.5f0, -1.0f0, NaN32, Inf32, Float16(2), Float16(-0.5), big"1.25", big"-3.5", big(Inf), big(NaN)]
    order = Any["", "a", "b", "ä", 'a', 'b', '\0', :a, :b, true, false, SubString("abc", 2), SubString("abc", 1, 1)]
    for (X, xs) in ((IntegerLike, ints), (Bounded, filter(x -> !(x isa BigInt), ints)), (FloatLike, floats), (Elementary, floats), (Comparable, order), (Arithmetic, Any[1//2, -3//4, 0//1, 1 + 2im, 0 + 0im, 1.5 - 2im]))
        fs = check_laws(X, xs); foreach(println, first(fs, 10)); @test isempty(fs)
    end
end

# the sets named in a signature's argument, not inside a kept form
sets_at(m) = [i for (i, p) in enumerate(Base.unwrap_unionall(m.sig).parameters) if any(X -> (q = p isa TypeVar ? p.ub : p) === X, SETS)]
@testset "no method at a set" begin
    fs = unique(op.f for X in SETS for op in TW.contract(X).operations)
    @test length(fs) > 30
    for f in fs, m in methods(f)
        (m.module === Base && isempty(sets_at(m))) || Base.moduleroot(m.module) !== Base || f in (==, isequal, isless) && any(p -> occursin("Dynamic", string(p)) || occursin("Compiled", string(p)), Base.unwrap_unionall(m.sig).parameters) || (println(m); @test false)
    end
    # finding 678, in a session: plain code at an abstract integer, and a trait under `FloatLike` declared after it
    f(v) = extrema(v); f(Integer[1, 0x02, 3])
    ci = only(m for m in methods(extrema, (Vector{Integer},)) if true); Base.infer_return_type(extrema, Tuple{Vector{Integer}})
    live() = [c for m in methods(Base._extrema_rf) for mi in Base.specializations(m) if mi isa Core.MethodInstance && isdefined(mi, :cache) for c in (mi.cache,) if c.max_world == typemax(UInt)]
    was = live()
    @eval module Under; using TraitWorld; @trait Sub <: FloatLike; @trait SubI <: IntegerLike; @trait SubC <: Comparable; end
    @test !isempty(was) && all(c -> c.max_world == typemax(UInt), was)
end

# a member's three kinds: under `Real` with a promotion, under `Real` without one, no `Number`; each defines the operations that determine the others
module M
using TraitWorld
for (X, S) in ((:Q, :(Q <: Real)), (:P, :(P <: Real)), (:W, :W))
    @eval struct $S; v::Float64; end
    for f in (:+, :-, :*, :/); @eval Base.$f(a::$X, b::$X) = $X($f(a.v, b.v)); end
    for f in (:(==), :<, :<=, :isless, :isequal); @eval Base.$f(a::$X, b::$X) = $f(a.v, b.v); end
    @eval begin
        Base.hash(a::$X, h::UInt) = hash(a.v, h)
        Base.zero(::Type{$X}) = $X(0.0); Base.zero(::$X) = $X(0.0); Base.one(::$X) = $X(1.0)
        Base.abs(a::$X) = $X(abs(a.v)); Base.sqrt(a::$X) = $X(sqrt(a.v)); Base.eps(a::$X) = $X(eps(a.v)); Base.typemax(::$X) = $X(Inf)
        Base.isnan(a::$X) = isnan(a.v); Base.oftype(::$X, x::Int) = $X(x); Base.oftype(::$X, x::Float64) = $X(x)
    end
end
Base.promote_rule(::Type{Q}, ::Type{Int}) = Q
Base.convert(::Type{Q}, x::Int) = Q(x)
Base.sign(a::Q) = Q(sign(a.v))                    # its own, which stays
@implement FloatLike Q
@implement FloatLike P
@implement FloatLike W
struct Pair2{T <: FloatLike} <: Real; a::T; b::T; end          # a family
for f in (:+, :-, :*, :/); @eval Base.$f(x::Pair2{T}, y::Pair2{T}) where {T <: FloatLike} = Pair2{T}($f(x.a, y.a), $f(x.b, y.b)); end
for f in (:(==), :isequal); @eval Base.$f(x::Pair2{T}, y::Pair2{T}) where {T <: FloatLike} = $f(x.a, y.a) && $f(x.b, y.b); end
for f in (:<, :<=); @eval Base.$f(x::Pair2{T}, y::Pair2{T}) where {T <: FloatLike} = $f(x.a, y.a); end
Base.isless(x::Pair2{T}, y::Pair2{T}) where {T <: FloatLike} = isless(x.a, y.a) || isequal(x.a, y.a) && isless(x.b, y.b)
Base.zero(::Type{Pair2{T}}) where {T <: FloatLike} = Pair2{T}(zero(T), zero(T))
Base.zero(x::Pair2{T}) where {T <: FloatLike} = zero(typeof(x))
Base.one(x::Pair2{T}) where {T <: FloatLike} = Pair2{T}(one(x.a), zero(x.a))
for f in (:abs, :sqrt, :eps, :typemax); @eval Base.$f(x::Pair2{T}) where {T <: FloatLike} = Pair2{T}($f(x.a), zero(x.b)); end
Base.isnan(x::Pair2{T}) where {T <: FloatLike} = isnan(x.a)
Base.oftype(x::Pair2{T}, n::Int) where {T <: FloatLike} = Pair2{T}(oftype(x.a, n), zero(x.b))
Base.oftype(x::Pair2{T}, n::Float64) where {T <: FloatLike} = Pair2{T}(oftype(x.a, n), zero(x.b))
@implement FloatLike Pair2{T} where {T <: FloatLike}
struct I8; v::Int8; end                                        # an integer that is no `Number`
for f in (:+, :-, :*); @eval Base.$f(a::I8, b::I8) = I8($f(a.v, b.v)); end
for f in (:(==), :isless, :isequal); @eval Base.$f(a::I8, b::I8) = $f(a.v, b.v); end
Base.hash(a::I8, h::UInt) = hash(a.v, h); Base.zero(::Type{I8}) = I8(0); Base.zero(::I8) = I8(0); Base.one(::I8) = I8(1); Base.oftype(::I8, n::Int) = I8(n); Base.Int(a::I8) = Int(a.v)
Base.typemin(::I8) = I8(typemin(Int8)); Base.typemax(::I8) = I8(typemax(Int8))
@implement IntegerLike I8
@implement Bounded I8
"An `AbstractFloat` with `+` alone: plain code's, and no member."
struct Half <: AbstractFloat; v::Float64; end
Base.:+(a::Half, b::Half) = Half(a.v + b.v)
end
idioms(x) = (x / 2, 2 / x, 2x, x * 2, x + 1, 1 + x, 1 - x, x - 1, -x, inv(x), sign(x), hypot(x, x), float(x), abs2(x), x^3, x^-2, max(x, 0), min(x, 0), max(x, x), clamp(x, 0, 1), one(typeof(x)), eps(typeof(x)), typemax(typeof(x)))
tests(x) = (x < 0, 0 < x, x <= 1, 1 <= x, iszero(x), isfinite(x), isinf(x), isnan(x))
@testset "a member gets what it lacks, at its own type" begin
    for X in (M.Q, M.P, M.W), v in (2.0, -0.5, 0.0, Inf, NaN)
        r = idioms(X(v)); @test all(y -> y isa X, r)
        @test all(((y, z),) -> isequal(y.v, z) || y.v ≈ z || y.v == z, zip(r, idioms(v)))
        @test tests(X(v)) === tests(v)
        fs = check_laws(FloatLike, Any[X(v)]); foreach(println, fs); @test isempty(fs)
    end
    x = M.Pair2(1.5f0, 2f0); @test all(y -> y isa M.Pair2{Float32}, idioms(x)) && tests(x) === tests(1.5f0) && idioms(x)[1] == M.Pair2(0.75f0, 1.0f0) / one(x) * one(x)
    @test isempty(check_laws(IntegerLike, Any[M.I8(3), M.I8(-4), M.I8(127)])) && M.I8(3) < 4 && 2 * M.I8(3) == M.I8(6) && abs(M.I8(-4)) == M.I8(4) && iszero(M.I8(0)) && typemax(M.I8) == M.I8(127)
    # what Base's methods give stays Base's; what the member defines stays its own; no method at a type that is not the member's
    wrote(f, ts...) = which(f, Tuple{ts...}).module === M
    @test !wrote(/, M.Q, Int) && wrote(/, M.P, Int) && wrote(/, M.W, Int) && wrote(-, M.Q) && !wrote(iszero, M.W) && !wrote(inv, M.P) && wrote(inv, M.W)
    @test sign(M.Q(-3.0)) === M.Q(-1.0) && length([m for m in methods(sign) if m.module === M && m.sig <: Tuple{Any, M.Q}]) == 1
    @test hypot(M.W(3e200), M.W(4e200)).v ≈ 5e200
end
@testset "plain types stay as they are" begin
    @test !(M.Half <: FloatLike) && !(M.Half <: Additive) && M.Half(1.0) + M.Half(2.0) === M.Half(3.0)
    @test_throws MethodError -M.Half(1.0)
    @test length(detect_ambiguities(Base)) <= 4
end

@testset "an operation at the type" begin
    @eval module A
        using TraitWorld
        @trait Unitary begin
            unit(::Type{Self})::Self
            Base.typemin(T::Type{Self})::Self
            label(::Type{Self})::String
            scale(x::Unitary, n::Int)::Self
        end
        struct U; v::Int; end
        unit(::Type{U}) = U(1); Base.typemin(::Type{U}) = U(0); label(::Type{U}) = "u"; scale(x::U, n::Int) = U(x.v * n)
        @implement Unitary U
        struct V{T}; v::T; end
        @implement Unitary V{T} where {T} begin
            unit(::Type{V{T}}) = V{T}(one(T))
            Base.typemin(::Type{V{T}}) = V{T}(zero(T))
            label(::Type{V{T}}) = "v"
            scale(x, n) = V{T}(x.v * n)
        end
        struct Held; u::U; end
        @implement Unitary Held by u
        fresh(::Type{T}) where {T <: Unitary} = scale(unit(T), 3)
        struct No; end
    end
    @test A.fresh(A.U) === A.U(3) && A.fresh(A.V{Float32}) === A.V(3f0) && A.unit(A.Held) === A.U(1) && A.label(A.Held) == "u"
    e = try @eval(A, @implement Unitary No); nothing catch e; e end
    @test e isa ImplementError && occursin("unit", sprint(showerror, e)) && occursin("Type{Self}", sprint(showerror, e))
    @test_throws Exception @eval(A, @trait Bad begin; unit2(::Type{Self})::Self = 1; end)
    @test_throws Exception @eval(A, @trait Bad2 begin; unit3(x::Int)::Int; end)
    @test Dynamic{A.Unitary}(A.U(2)) isa A.Unitary && A.scale(Dynamic{A.Unitary}(A.U(2)), 2) === A.U(4)
end
@testset "boxes" begin
    for (X, x) in ((FloatLike, 2.5f0), (IntegerLike, Int8(5)), (FloatLike, M.W(2.5)))
        b = Dynamic{X}(x)
        @test isequal(b + 1, x + 1) && isequal(1 - b, 1 - x) && isequal(2 * b, 2 * x) && (b < 3) === (x < 3) && (3 <= b) === (3 <= x) && isequal(abs(b), abs(x)) && iszero(b) === false && isequal(-b, -x)
        X === FloatLike && @test isequal(b / 2, x / 2) && isequal(1 / b, 1 / x) && isfinite(b) && !isinf(b) && isequal(inv(b), inv(x)) && isequal(sign(b), sign(x)) && isequal(b^2, x^2) && isequal(max(b, 0), max(x, 0)) && isequal(abs2(b), abs2(x))
    end
    @test isequal(exp(Dynamic{Elementary}(1.0)), exp(1.0))
    @test sort([Dynamic{Comparable}(s) for s in ("b", "a")])[1] == "a"
end

@testset "the engine at a bound" begin
    @eval module E
        using TraitWorld
        @trait_module
        p1(total::T, n::Int) where {T <: FloatLike} = total / n
        p2(v::T) where {T <: FloatLike} = one(T) - v
        p3(v::T) where {T <: FloatLike} = 1 - v^2
        p4(v::T) where {T <: FloatLike} = (iszero(v) || v < 0 || !isfinite(v)) ? eps(T) : -v / 2v
        p5(a::T, b::T) where {T <: FloatLike} = sign(a) == sign(b) ? hypot(a, b) : typemax(T)
        p6(v::T, w::Int) where {T <: FloatLike} = clamp(w * v, 0, 1) + max(v, 0)
        p7(n::T) where {T <: IntegerLike} = (iszero(n) || n < 1 || 3 <= n) ? one(T) : abs(-n)
        p8(v::T) where {T <: Elementary} = -sin(v) * exp(v) + inv(v)
        p9(a::K, b::K) where {K <: Comparable} = isless(a, b) ? a : b
        r1(v::T) where {T <: FloatLike} = 0.5 * v
        (r2(v::T)::T) where {T <: FloatLike} = exp(v)
        (r3(n::T)::T) where {T <: IntegerLike} = n + 1
        (r4(n::T)::T) where {T <: IntegerLike} = n / 2
    end
    r = Base.invokelatest(check_bounds, E); v = Dict(string(x.method.name) => x.verdict for x in r.verdicts)
    for x in r.verdicts; ok = (x.verdict === :pass) == startswith(string(x.method.name), "p"); ok || println(x.method.name, " ", x.verdict, " ", [string(f.what) for f in x.faults]); @test ok; end
    @test length(v) == 13
end
println("n259: OK")
