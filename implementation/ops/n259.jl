# The part of gate n259 that needs the engine: the plain idioms at the number sets' bounds, and the twins that must be refused.
using TraitWorld, Test
@testset "the engine at a bound" begin
    @test @eval(module E
        using TraitWorld
        @enforce_fully_typed @trait_module
        export p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12
        (p1(total::T, n::Int)::T) where {T <: FloatLike} = total / n
        (p2(v::T)::T) where {T <: FloatLike} = one(T) - v
        (p3(v::T)::T) where {T <: FloatLike} = 1 - v^2
        (p4(v::T)::T) where {T <: FloatLike} = (iszero(v) || v < 0 || !isfinite(v)) ? eps(T) : -v / 2v
        (p5(a::T, b::T)::T) where {T <: FloatLike} = sign(a) == sign(b) ? hypot(a, b) : typemax(T)
        (p6(v::T, w::Int)::T) where {T <: FloatLike} = min(w * v, 1) + max(v, 0)
        (p7(n::T)::T) where {T <: IntegerLike} = (iszero(n) || n < 1 || 3 <= n) ? one(T) : abs(-n)
        (p8(v::T)::T) where {T <: Elementary} = -sin(v) * exp(v) + inv(v)
        (p10(v::T)::T) where {T <: FloatLike} = (v == 0 || 1 != v) ? max(1, v) : min(0, v)
        (p11(n::T)::Bool) where {T <: IntegerLike} = n == 0 || 2 == n
        (p12(v::T)::T) where {T <: FloatLike} = 0.5 * v        # (beside a `Float64` the wider of the two, and a `T` takes a `Float64`)
        (p9(a::K, b::K)::K) where {K <: Comparable} = isless(a, b) ? a : b
    end) isa Module
    r = Base.invokelatest(check_bounds, E)
    @test length(r.verdicts) == 12 && all(v -> v.verdict === :pass, r.verdicts)
    @test E.p12(3.0f0) === 1.5f0 && E.p12(Float16(3)) === Float16(1.5) && E.p12(3.0) === 1.5 && E.p12(big(3.0)) == big(1.5)
    for (k, def) in enumerate((:((r(v::T)::T) where {T <: FloatLike} = exp(v)),
                               :((r(n::T)::T) where {T <: IntegerLike} = n + 1), :((r(n::T)::T) where {T <: IntegerLike} = n / 2)))
        M = Symbol(:R, k)
        e = try Core.eval(Main, Expr(:toplevel, :(module $M; using TraitWorld; @enforce_fully_typed @trait_module; export r; $def; end))); nothing catch e; e end
        @test e isa PackageCheckError
        @test occursin("refused 1 of 1", sprint(showerror, e))
    end
end
