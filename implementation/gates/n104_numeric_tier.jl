# project: TraitWorld
# Gate (W-192 FT-T2; traits §10.1, §10.6, §14.1): the numeric tier.
# - Base declares `Additive`, `Arithmetic <: Additive`, `Base.Comparable`, `Bounded`, and `IntegerLike` and `FloatLike`
#   each `<: All{Arithmetic, Equatable, Comparable}`; its members are concrete types and closed families: the fixed-width
#   integers and `BigInt`, the IEEE floats and `BigFloat`, `Rational` (`Arithmetic`, `Comparable`) and `Complex`
#   (`Arithmetic`) of them, the fixed-width integers (`Bounded`), and `String`, `SubString{String}`, `Char`, `Symbol` and `Bool`
#   (`Comparable`); `Bool` is no `Additive`, `Number`, `Real` and `Signed` are none, a `Complex` is no `Comparable`, `BigInt` and the floats no `Bounded`; BaseTraits and `TraitBase` export them;
# - the laws' test (`check_laws`) over Base's members: same-type results, `zero` and `one` the identities, `+` and `*`
#   commutative, and associative and distributive where exact (the integers modulo 2^n where `+` wraps); the order total
#   and transitive (`NaN` last, `-0.0` before `0.0`); the bound; `isnan`, `eps`, `typemax` as the infinity; `Int(oftype)`,
#   `<=` by the order, `+` wrapping at the width, the laws over ℤ for `BigInt`. A symbolic member is tested for its
#   types;
# - the control: a member that breaks each law is found (a `+` that does not commute, a wrong `zero`, a wrong `one`, an
#   `oftype` that shifts, an order that is not total, one that is not transitive, a value above `typemax`, a saturating
#   `+`, a wrong `isnan`);
# - a box of each trait: arithmetic and the order on the value it holds.
#     julia --project=<TraitWorld> n104_numeric_tier.jl
using TraitWorld, Test
const Comparable_ = Base.Comparable

@testset "the hierarchy and Base's members" begin
    @test Arithmetic <: Additive && IntegerLike <: Arithmetic && IntegerLike <: Base.Equatable && IntegerLike <: Comparable_
    @test FloatLike <: Arithmetic && FloatLike <: Base.Equatable && FloatLike <: Comparable_
    @test Comparable === Comparable_ && TraitBase.Comparable === Comparable_ && TraitBase.Arithmetic === Base.Arithmetic
    for T in (Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, BigInt)
        @test T <: IntegerLike && T <: Arithmetic && T <: Additive && T <: Comparable_ && T <: Base.Equatable
        @test (T <: Bounded) == (T !== BigInt)
        @test !(T <: FloatLike)
    end
    for T in (Float16, Float32, Float64, BigFloat)
        @test T <: FloatLike && T <: Arithmetic && T <: Comparable_ && !(T <: IntegerLike) && !(T <: Bounded)
    end
    for T in (Rational{Int}, Rational{Int8}, Rational{BigInt})
        @test T <: Arithmetic && T <: Comparable_ && !(T <: IntegerLike) && !(T <: FloatLike)
    end
    for T in (Complex{Int}, Complex{Float64}, Complex{BigFloat}, Complex{Rational{Int}})
        @test T <: Arithmetic && !(T <: Comparable_)
    end
    @test !(Bool <: Additive) && !(Complex{Bool} <: Arithmetic) && !(Rational{Bool} <: Arithmetic)
    @test !(Signed <: IntegerLike) && !(Number <: Arithmetic) && !(Real <: Comparable_)
    @test !(Char <: Additive) && !(String <: Additive) && !(Bool <: Bounded)
    @test all(T -> T <: Comparable_, (String, SubString{String}, Char, Symbol, Bool))   # the keys of an ordered table
end

ints = Any[Int8(0), Int8(1), Int8(-3), typemax(Int8), typemin(Int8), 0, 1, -7, typemax(Int), UInt8(0), UInt8(200),
           typemax(UInt8), Int128(5), big(0), big(10)^20, big(-3)]
floats = Any[0.0, -0.0, 1.5, -2.25, Inf, -Inf, NaN, 5e-324, 1e300, 0.5f0, -1.0f0, NaN32, Float16(2), big"1.25", big"-3.5"]
exact = Any[1//2, -3//4, 0//1, 5//1, Int8(1)//Int8(2), Int8(100)//Int8(1), 1 + 2im, -3 + 0im, 0 + 0im]
complexf = Any[1.5 + 2.0im, NaN + 0.0im, -0.0 + 1.0im]
@testset "the laws over Base's members" begin
    for (X, xs) in ((IntegerLike, ints), (FloatLike, floats), (Arithmetic, exact), (Arithmetic, complexf),
                    (Comparable_, Any[1//2, -1//3, 0//1, 0.0, -0.0, NaN, Inf, 1, -2]), (Bounded, Any[Int8(5), typemin(Int8), UInt64(3), typemax(UInt64)]))
        fs = check_laws(X, xs)
        isempty(fs) || foreach(println, fs)
        @test isempty(fs)
    end
    # a sample that is no member
    @test !isempty(check_laws(IntegerLike, Any[1.5])) && !isempty(check_laws(Comparable_, Any[1 + 2im]))
end

# The controls: one wrapper type per broken law, `IW{K}` over an `Int` (an `IntegerLike`, `Bounded`) and `FW{K}` over a
# `Float64` (a `FloatLike`), each member joined by its owner, each `K` overriding one method
struct IW{K}; x::Int; end
for f in (:+, :-, :*)
    @eval Base.$f(a::IW{K}, b::IW{K}) where {K} = IW{K}($f(a.x, b.x))
    @eval Base.$f(a::IW{K}, n::Int) where {K} = IW{K}($f(a.x, n))
end
Base.zero(::IW{K}) where {K} = IW{K}(0)
Base.zero(::Type{IW{K}}) where {K} = IW{K}(0)
Base.one(::IW{K}) where {K} = IW{K}(1)
Base.oftype(::IW{K}, n::Int) where {K} = IW{K}(n)
Base.:(==)(a::IW{K}, b::IW{K}) where {K} = a.x == b.x
Base.isequal(a::IW{K}, b::IW{K}) where {K} = a.x == b.x
Base.hash(a::IW, h::UInt) = hash(a.x, h)
Base.isless(a::IW{K}, b::IW{K}) where {K} = a.x < b.x
Base.:(<=)(a::IW{K}, b::IW{K}) where {K} = a.x <= b.x
Base.Int64(a::IW) = a.x
Base.typemin(::IW{K}) where {K} = IW{K}(typemin(Int))
Base.typemax(::IW{K}) where {K} = IW{K}(typemax(Int))
Base.:+(a::IW{:noncomm}, b::IW{:noncomm}) = IW{:noncomm}(2a.x + b.x)
Base.zero(::IW{:zero}) = IW{:zero}(1)
Base.one(::IW{:one}) = IW{:one}(2)
Base.oftype(::IW{:oftype}, n::Int) = IW{:oftype}(n + 1)
Base.isless(a::IW{:total}, b::IW{:total}) = false
Base.isless(a::IW{:trans}, b::IW{:trans}) = mod(b.x - a.x, 3) == 1
Base.:(<=)(a::IW{:trans}, b::IW{:trans}) = !isless(b, a)
Base.:+(a::IW{:sat}, b::IW{:sat}) = IW{:sat}(Int(clamp(widen(a.x) + b.x, typemin(Int), typemax(Int))))
Base.typemax(::IW{:bound}) = IW{:bound}(5)
const KS = (:ok, :noncomm, :zero, :one, :oftype, :total, :trans, :sat, :bound)
for K in KS
    @eval @implement IntegerLike IW{$(QuoteNode(K))}
    @eval @implement Bounded IW{$(QuoteNode(K))}
end
struct FW{K}; x::Float64; end
for f in (:+, :-, :*, :/)
    @eval Base.$f(a::FW{K}, b::FW{K}) where {K} = FW{K}($f(a.x, b.x))
end
for f in (:zero, :one, :eps, :typemax, :abs, :sqrt)
    @eval Base.$f(a::FW{K}) where {K} = FW{K}($f(a.x))
end
Base.zero(::Type{FW{K}}) where {K} = FW{K}(0.0)
Base.oftype(::FW{K}, n::Int) where {K} = FW{K}(n)
Base.oftype(::FW{K}, x::Float64) where {K} = FW{K}(x)
Base.:(<)(a::FW{K}, b::FW{K}) where {K} = a.x < b.x
Base.:(<=)(a::FW{K}, b::FW{K}) where {K} = a.x <= b.x
Base.isnan(a::FW) = isnan(a.x)
Base.:(==)(a::FW{K}, b::FW{K}) where {K} = a.x == b.x
Base.isequal(a::FW{K}, b::FW{K}) where {K} = isequal(a.x, b.x)
Base.hash(a::FW, h::UInt) = hash(a.x, h)
Base.isless(a::FW{K}, b::FW{K}) where {K} = isless(a.x, b.x)
Base.isnan(a::FW{:nan}) = false
for K in (:ok, :nan)
    @eval @implement FloatLike FW{$(QuoteNode(K))}
end

@testset "the controls: a member that breaks each law is found" begin
    xs(K) = Any[IW{K}(v) for v in (0, 1, 2, -5, 7)]
    @test isempty(check_laws(IntegerLike, xs(:ok))) && isempty(check_laws(Bounded, xs(:ok)))
    found(X, K, law) = (fs = check_laws(X, K isa Symbol ? xs(K) : K); any(f -> occursin(law, f.law), fs))
    @test found(Additive, :noncomm, "+ is commutative")
    @test found(Additive, :zero, "zero(a) is the identity")
    @test found(Arithmetic, :one, "one(a) is the identity")
    @test found(IntegerLike, :oftype, "Int(oftype(a, n)) == n")
    @test found(Comparable_, :total, "exactly one of")
    @test found(Comparable_, :trans, "transitive")
    @test found(IntegerLike, :sat, "wraps at the member's width")
    @test found(Bounded, :bound, "typemin(a) <= a <= typemax(a)")
    fl(K) = Any[FW{K}(v) for v in (0.0, 1.5, NaN, -2.0)]
    @test isempty(check_laws(FloatLike, fl(:ok)))
    @test found(FloatLike, fl(:nan), "isnan(a) == !(a == a)")
end

# a symbolic number: an `Arithmetic` whose `==` is an expression, tested for its types only
struct Num <: Real; ex::Any; end
for f in (:+, :-, :*)
    @eval Base.$f(a::Num, b::Num) = Num(Expr(:call, $(QuoteNode(f)), a.ex, b.ex))
end
Base.zero(::Num) = Num(0)
Base.zero(::Type{Num}) = Num(0)
Base.one(::Num) = Num(1)
Base.oftype(::Num, n::Int) = Num(n)
Base.:(==)(a::Num, b::Num) = Num(Expr(:call, :(==), a.ex, b.ex))
@implement Arithmetic Num
@testset "a symbolic number" begin
    @test Num <: Arithmetic && !(Num <: Base.Equatable)
    @test isempty(check_laws(Arithmetic, Any[Num(:x), Num(:y)]))
end

@testset "boxes" begin
    # a box opens its object at the operations with one value of the trait; two boxes may hold two members, so no box
    # forwards an operation with a second `Self` argument (traits §10.6)
    d = Dynamic{IntegerLike}(Int8(3))
    @test d + 4 === 7 && d - 1 === 2 && d * 2 === 6 && one(d) === Int8(1) && zero(d) === Int8(0)
    @test oftype(d, 5) === Int8(5) && Int(d) === 3 && isless(d, Int8(4)) && isequal(d, Int8(3)) && d == 3
    @test hash(d) == hash(Int8(3))
    @test_throws MethodError d + d
    @test_throws MethodError d + Int8(4)
    g = Dynamic{FloatLike}(2.0)
    @test !isnan(g) && eps(g) === eps(2.0) && typemax(g) === Inf && isequal(g, 2.0) && abs(g) === 2.0 && sqrt(g) === sqrt(2.0)
    @test oftype(g, 0.5) === 0.5
    @test g / 4.0 === 0.5 && 4.0 / g === 2.0 && Dynamic{FloatLike}(2.0f0) * 0.5 === 1.0      # (stated beside a `Float64`)
    @test_throws MethodError g / g
    o = Dynamic{Comparable_}(1//2)
    @test isless(o, 3//4) && isequal(o, 1//2) && hash(o) == hash(1//2)
    b = Dynamic{Bounded}(Int8(1))
    @test typemin(b) === typemin(Int8) && typemax(b) === typemax(Int8)
    a = Dynamic{Arithmetic}(1 + 2im)
    @test one(a) === 1 + 0im && oftype(a, 2) === 2 + 0im
end
@testset "FloatLike's operations and defaults" begin
    @test 1.0 < 2.0 && !(NaN < 1.0) && max(NaN, 1.0) !== 1.0 && clamp(3.0, 0.0, 1.0) === 1.0 && abs2(-2.0f0) === 4.0f0
    x = FW{:ok}(-2.0)      # a member with no method of the defaults' functions: the defaults serve it
    @test max(x, FW{:ok}(1.0)).x === 1.0 && min(x, FW{:ok}(1.0)).x === -2.0 && abs2(x).x === 4.0 && (x ^ 3).x === -8.0
    m1 = -1        # (a power held in a variable: a literal power is Base's `literal_pow`, `x ^ -1` its `inv`, outside the contract)
    @test (x ^ m1).x === -0.5 && clamp(x, FW{:ok}(-1.0), FW{:ok}(1.0)).x === -1.0 && isnan(max(FW{:ok}(NaN), x).x)
    @test Complex{Rational{Int}} <: Arithmetic
end
println("n104_numeric_tier: OK")
