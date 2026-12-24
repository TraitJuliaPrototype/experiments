# Gate (finding 666; stage ops): what the number sets state. Every operation holds at Base's members as the operation that determines it says (the laws);
# no operation of a set is a method at the set (finding 678: such a method makes plain code at an abstract number rest on the set's members), so a trait declared
# under one ends no plain code; a member gets what it lacks at its own type and nothing it has, by the method table (findings 690, 691): the same for one type
# and for a family, never in place of the owner's method, an error where the owner's promotion leads elsewhere, at a foreign type (694), and at a later method; an operation at the type in `@trait`; `Comparable`'s members; and the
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
    @test length(fs) >= 30
    @test length(detect_ambiguities(Base)) <= 4
    # (`==` at a set beside a plain argument: `Equatable`'s and `Comparable`'s kept forms, whose other argument is any value of the set)
    for f in fs, m in methods(f)
        f in (==, isequal, isless) || Base.moduleroot(m.module) !== Base || isempty(sets_at(m)) || (println(m); @test false)
    end
    # finding 678, in a session: plain code at an abstract integer, and a trait under `FloatLike` declared after it
    extrema(Integer[1, 0x02, 3])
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
idioms(x) = (max(0, x), min(0, x), x / 2, 2 / x, 2x, x * 2, x + 1, 1 + x, 1 - x, x - 1, -x, inv(x), sign(x), hypot(x, x), float(x), abs2(x), x^3, x^-2, max(x, 0), min(x, 0), max(x, x), one(typeof(x)), eps(typeof(x)), typemax(typeof(x)))
tests(x) = (x == 0, 0 == x, x != 1, x < 0, 0 < x, x <= 1, 1 <= x, iszero(x), isfinite(x), isinf(x), isnan(x))
@testset "a member gets what it lacks, at its own type" begin
    for X in (M.Q, M.P, M.W), v in (2.0, -0.5, 0.0, Inf, NaN)
        r = idioms(X(v)); @test all(y -> y isa X, r)
        @test all(((y, z),) -> isequal(y.v, z) || y.v ≈ z, zip(r, idioms(v)))
        @test tests(X(v)) === tests(v)
        fs = check_laws(FloatLike, Any[X(v)]); foreach(println, fs); @test isempty(fs)
    end
    x = M.Pair2(1.5f0, 2f0); @test all(y -> y isa M.Pair2{Float32}, idioms(x)) && tests(x) === tests(1.5f0) && idioms(x)[3] == x / M.Pair2(2f0, 0f0) && idioms(x)[7] == M.Pair2(2.5f0, 2f0)
    @test isempty(check_laws(IntegerLike, Any[M.I8(3), M.I8(-4), M.I8(127)])) && M.I8(3) < 4 && 2 * M.I8(3) == M.I8(6) && abs(M.I8(-4)) == M.I8(4) && iszero(M.I8(0)) && typemax(M.I8) == M.I8(127)
    # what Base's methods give stays Base's; what the member defines stays its own; no method at a type that is not the member's
    wrote(f, ts...) = which(f, Tuple{ts...}).module === M
    @test !wrote(/, M.Q, Int) && wrote(/, M.P, Int) && wrote(/, M.W, Int) && wrote(-, M.Q) && !wrote(iszero, M.W) && !wrote(inv, M.P) && wrote(inv, M.W)
    @test !wrote(==, M.Q, Int) && wrote(==, M.P, Int) && wrote(==, Int, M.W) && wrote(max, M.Q, M.Q) && !wrote(max, M.Q, Int)
    # the edges, where Base's floats are the measure
    for X in (M.Q, M.P, M.W)
        for (a, b) in ((-0.0, 0.0), (0.0, -0.0), (NaN, -Inf), (-Inf, NaN), (Inf, -Inf), (NaN, NaN), (1.0, 2.0)), f in (max, min, hypot)
            @test f(X(a), X(b)).v === f(a, b) || isnan(f(a, b)) && isnan(f(X(a), X(b)).v)
        end
        for a in (-0.0, 0.0, 2.0, -2.0, 0.5, 1.0, -1.0, Inf, -Inf, NaN)
            @test all(n -> isequal((X(a)^n).v, a^n), (0, 1, 2, 3, -1, -2, -3, typemin(Int)))
            @test all(f -> isequal(f(X(a)).v, f(a)), (-, inv, sign, float, abs2)) && all(f -> f(X(a)) === f(a), (iszero, isfinite, isinf))
        end
    end
    @test sign(M.Q(-3.0)) === M.Q(-1.0) && length([m for m in methods(sign) if m.module === M && m.sig <: Tuple{Any, M.Q}]) == 1
    @test hypot(M.W(3e200), M.W(4e200)).v ≈ 5e200
end
# finding 691: what is written goes by the method table. Each of Base's methods that serves a call of the table at a number of a package's, whatever
# it is under, is named in the call's row (`src/derive.jl`): one that Base gains later fails here
@testset "the table names each of Base's methods" begin
    for sup in (Any, Number, Real, AbstractFloat, Integer, Signed, Unsigned)
        S, F = gensym(:Under), gensym(:Family); @eval struct $S <: $sup; v::Int; end; @eval struct $F{V} <: $sup; v::V; end
        for n in (S, F), (Y, f, args, _, base) in TW._DERIVED
            T = Base.invokelatest(getglobal, @__MODULE__, n)
            for match in Base._methods_by_ftype(TW._member_call(f, args, T), -1, Base.get_world_counter())
                TW._is_trait_method(match.method) && continue
                ok = TW._listed(match.method, base) !== nothing; ok || println("not in the row of ", f, " ", args, ": ", match.method); @test ok
            end
        end
    end
end
# one number in two spellings, `S` and `S{V}`, under each supertype, with no promotion, one to itself and one to `Float64`: the same methods, or the same error
number(M, sup, prom, fam; own = nothing) = begin
    T = fam ? :(S{V}) : :S; F = fam ? :V : :Float64; wh(ex) = fam ? Expr(:where, ex, :(V <: AbstractFloat)) : ex
    def(call, body) = Expr(:(=), wh(call), body); mk(v) = fam ? :(S{V}($v)) : :(S($v))
    p = prom === :none ? [] : [def(:(Base.promote_rule(::Type{$T}, ::Type{Int})), prom === :self ? T : F), def(:(Base.convert(::Type{$T}, x::Int)), mk(:($F(x))))]
    prom === :float && push!(p, def(:(Base.convert(::Type{$F}, x::$T)), :(x.v)))
    Core.eval(Main, Expr(:toplevel, Expr(:module, true, M, Expr(:block, :(using TraitWorld),
        fam ? :(struct S{V <: AbstractFloat} <: $sup; v::V; S{V}(v::AbstractFloat) where {V <: AbstractFloat} = new{V}(V(v)); end) : :(struct S <: $sup; v::Float64; end),
        [def(:(Base.$g(a::$T, b::$T)), mk(:($g(a.v, b.v)))) for g in (:+, :-, :*, :/)]..., [def(:(Base.$g(a::$T, b::$T)), :($g(a.v, b.v)::Bool)) for g in (:(==), :isequal, :<, :<=, :isless)]...,
        def(:(Base.hash(a::$T, h::UInt)), :(hash(a.v, h)::UInt)), def(:(Base.zero(::Type{$T})), mk(:(zero($F)))), def(:(Base.zero(::$T)), mk(:(zero($F)))), def(:(Base.one(::$T)), mk(:(one($F)))),
        [def(:(Base.$g(a::$T)), mk(:($g(a.v)))) for g in (:abs, :sqrt, :eps, :typemax)]..., def(:(Base.isnan(a::$T)), :(isnan(a.v))),
        def(:(Base.oftype(::$T, x::Int)), mk(:($F(x)))), def(:(Base.oftype(::$T, x::Float64)), mk(:($F(x)))), p..., own === nothing ? nothing : own))))
    getglobal(Main, M)
end
member!(M, fam, block...) = try Core.eval(M, Expr(:macrocall, Symbol("@implement"), LineNumberNode(1), :FloatLike, fam ? :(S{V} where {V <: AbstractFloat}) : :S, block...)); "" catch e; e isa ImplementError || rethrow(); sprint(showerror, e) end
written(M) = Base.invokelatest(() -> sort([string(m.name, " ", replace(string(Base.unwrap_unionall(m.sig).parameters[2:end]), r"[\w.]*S\{V[^}]*\}" => "S", r"[\w.]*\bS\b" => "S")) for f in unique(r[2] for r in TW._DERIVED) for m in methods(f) if m.module === M && TW._is_written(m)]))
@testset "one type and a family, by the table" begin
    k = 0
    for sup in (:Any, :Number, :Real, :AbstractFloat), prom in (sup === :Any ? (:none,) : (:none, :self, :float))
        k += 1; A = number(Symbol(:One, k), sup, prom, false); B = number(Symbol(:Fam, k), sup, prom, true)
        a, b = member!(A, false), member!(B, true)
        if prom === :float
            @test occursin("promote", a) && occursin("Float64", a) && occursin("fix", a) && occursin("promote", b) && isempty(written(A)) && isempty(written(B))
        else
            wa, wb = written(A), written(B); a == b == "" && wa == wb || println(sup, " ", prom, ": ", a, b, "\n one type: ", setdiff(wa, wb), "\n family: ", setdiff(wb, wa))
            @test a == b == "" && wa == wb && !isempty(wa)
        end
    end
end
@testset "the owner's own method" begin       # finding 690
    own = :(Base.max(a::S{V}, b::S{V}) where {V <: AbstractFloat} = S{V}(V(42)))
    M1 = number(:OwnBefore, :Number, :none, true; own); @test member!(M1, true) == "" && Base.invokelatest(() -> max(M1.S{Float32}(1f0), M1.S{Float32}(2f0)).v === 42f0)
    M2 = number(:OwnInBlock, :Number, :none, true); @test member!(M2, true, :(begin Base.max(a, b) = S{V}(V(42)) end)) == "" && Base.invokelatest(() -> max(M2.S{Float32}(1f0), M2.S{Float32}(2f0)).v === 42f0)
    # one that serves a part and would tie with the one to write
    M3 = number(:OwnPart, :Any, :none, true; own = :(Base.:+(a::S{Float64}, n::Integer) = a)); e = member!(M3, true); @test occursin("ambiguous", e) && occursin("fix", e)
    # one for a part, more specific: both
    M4 = number(:OwnNarrow, :Any, :none, true; own = :(Base.:+(a::S{Float64}, n::Int) = S{Float64}(42.0))); @test member!(M4, true) == ""
    @test Base.invokelatest(() -> (M4.S{Float64}(1.0) + 1).v == 42 && (M4.S{Float32}(1f0) + 1).v == 2)
    # after the membership: refused, with the membership and the fix; a redeclaration's block may define it
    M5 = number(:OwnAfter, :Number, :none, false); @test member!(M5, false) == ""
    e = try Core.eval(M5, :(Base.hypot(a::S, b::S) = a)); "" catch e; e isa ImplementError || rethrow(); sprint(showerror, e) end
    @test occursin("@implement FloatLike", e) && occursin("hypot", e) && occursin("before `@implement`, or in its block", e)
    @test Base.invokelatest(() -> hypot(M5.S(3.0), M5.S(4.0)).v == 5)
    @test (Core.eval(M5, :(Base.max(a::S, b::Real) = a)); true)           # less specific: none of the written ones' calls
    @test member!(M5, false, :(begin Base.hypot(a, b) = S(42.0) end)) == "" && Base.invokelatest(() -> hypot(M5.S(3.0), M5.S(4.0)).v == 42 && (M5.S(3.0) + 1).v == 4)
    e = try Core.eval(M5, :(Base.:+(a::S, n::Int) = a)); "" catch e; sprint(showerror, e) end; @test occursin("has written", e)
end
@testset "a foreign type" begin               # finding 694
    M6 = number(:Foreign, :Number, :none, false); Core.eval(Main, :(module Pirate; using TraitWorld; import ..Foreign: S; end))
    e = member!(Main.Pirate, false); @test occursin("does not own the type", e) && occursin("max(::", e) && occursin("fix", e) && isempty(written(Main.Pirate)) && Base.invokelatest(() -> !(M6.S <: FloatLike))
    # a package's own trait below the set takes what is in the set already, Base's floats and another package's number: nothing is missing, nothing written
    M7 = number(:Held, :Number, :none, false); @test member!(M7, false) == ""
    k = length(written(M7))
    Core.eval(Main, :(module Below; using TraitWorld; import ..Held: S; @trait Small <: FloatLike; @implement Small Float16; @implement Small Float64; @implement Small BigFloat; @implement Small S; end))
    @test Base.invokelatest(() -> Float16 <: Main.Below.Small && M7.S <: Main.Below.Small) && isempty(written(Main.Below)) && length(written(M7)) == k > 0
end
@testset "plain types stay as they are" begin
    # a program that loads no library infers over Base's own methods (Julia's test, `Compiler/test/inference.jl`)
    plain = `$(joinpath(Sys.BINDIR, Base.julia_exename())) --startup-file=no -e 'exit(all(f -> only(Base.return_types(() -> Val(hasmethod(f, Tuple{Int, Any})), ())) === Val{false}, (+, *, /)) ? 0 : 1)'`
    @test success(plain)
    @test !(M.Half <: FloatLike) && !(M.Half <: Additive) && M.Half(1.0) + M.Half(2.0) === M.Half(3.0)
    @test_throws MethodError -M.Half(1.0)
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
        @test isequal(b + 1, x + 1) && isequal(1 - b, 1 - x) && isequal(2 * b, 2 * x) && (b < 3) === (x < 3) && (3 <= b) === (3 <= x) && isequal(abs(b), abs(x)) && iszero(b) === false && isequal(-b, -x) && b != 1 && (b == 0) === (x == 0) && 3 != b
        X === FloatLike && @test isequal(min(b, 1), min(x, 1)) && isequal(min(1, b), min(1, x)) && isequal(max(3, b), max(3, x)) && isequal(float(b), x) && isequal(2 / b, 2 / x)
        X === FloatLike && @test isequal(b / 2, x / 2) && isequal(1 / b, 1 / x) && isfinite(b) && !isinf(b) && isequal(inv(b), inv(x)) && isequal(sign(b), sign(x)) && isequal(b^2, x^2) && isequal(max(b, 0), max(x, 0)) && isequal(abs2(b), abs2(x))
    end
    @test isequal(exp(Dynamic{Elementary}(1.0)), exp(1.0))
    @test sort([Dynamic{Comparable}(s) for s in ("b", "a")])[1] == "a"
end

# the engine is compiled into the library by a preference: a process of its own (../ops/n259.jl)
@testset "the engine at a bound" begin
    d = mktempdir()
    c = addenv(`$(joinpath(Sys.BINDIR, Base.julia_exename())) --startup-file=no --project=$(dirname(Base.active_project())) $(joinpath(@__DIR__, "..", "ops", "n259.jl"))`,
               "JULIA_DEPOT_PATH" => join([d; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
    b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); success(p) || println(last(String(take!(b)), 6000)); @test success(p)
end
println("n259: OK")
