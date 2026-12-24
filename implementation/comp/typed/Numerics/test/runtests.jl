# The plain tests; `S:` marks an argument the typed package restricts (the original after it).
using Test, Numerics
@testset "Numerics" begin
    v = [2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0]
    @test mean(v) == 5.0 && mean(1:4) == 2.5 && mean(x -> x^2, [1, 2, 3]) == 14 / 3 && mean([x for x in v if x > 4]) == 6.5        # S: mean(x for x in v if x > 4)
    @test var(v; corrected = false) ≈ 4.0 && std(v; corrected = false) ≈ 2.0 && var([1, 2, 3, 4]) ≈ 5 / 3
    @test median(v) == 4.5 && median([3, 1, 2]) == 2.0 && quantile(v, 0) == 2.0 && quantile(v, 1) == 9.0 && quantile([1, 2], 0.25) == 1.25
    @test_throws ArgumentError mean(Float64[])
    @test_throws ArgumentError var([1.0])
    @test_throws DomainError quantile(v, 1.5)
    w = standardize!(copy(v)); @test abs(mean(w)) < 1e-12 && std(w) ≈ 1
    @test rollingmean([1, 2, 3, 4], 2) == [1.5, 2.5, 3.5] && rollingmean(v, 8) == [5.0]
    fit = linefit([1, 2, 3], [3.0, 5.0, 7.0])
    @test fit.intercept ≈ 1 && fit.slope ≈ 2 && fit.residual < 1e-20 && predict(fit, 10.0) ≈ 21        # S: predict(fit, 10)
    @test_throws DimensionMismatch linefit([1, 2], [1.0])
    @test sprint(show, LineFit(1.0, 2.0, 0.0)) == "1.0 + 2.0 x"
    itp = Interpolant([3.0, 1.0, 2.0], [30.0, 10.0, 20.0])
    @test itp(1.5) == 15.0 && itp(3.0) == 30.0 && itp.([1.0, 2.5]) == [10.0, 25.0] && itp(2.0) == 20.0        # S: itp(2)
    @test_throws DomainError itp(4.0)
    @test Interpolant([0.0, 1.0], [0.0, 2.0]; extrapolate = true)(3.0) == 6.0        # S: Interpolant([0, 1], [0, 2]; …)(3)
    @test trapezoid([0.0, 1.0, 3.0], [0.0, 1.0, 1.0]) == 2.5 && isapprox(trapezoid(x -> x^2, 0.0, 3.0; n = 1000), 9; atol = 1e-4)        # S: trapezoid(x -> x^2, 0, 3; …)
    @test bisect(x -> x^2 - 2, 0.0, 2.0) ≈ sqrt(2) && bisect(x -> x, 0.0, 1.0) == 0        # S: bisect(x -> x, 0, 1)
    @test_throws ArgumentError bisect(x -> x^2 + 1, 0.0, 1.0)
    @test_throws NoConvergence bisect(x -> x^2 - 2, 0.0, 2.0; maxsteps = 3)
    @test sprint(showerror, NoConvergence("the bisection", 3)) == "NoConvergence: the bisection after 3 steps"
    tr = integrate((u, t) -> -u, 1.0, (0.0, 1.0); steps = 50)
    @test last(tr)[2] ≈ exp(-1) atol = 1e-8
    @test length(tr) == 51 && length(integrate((u, t) -> -u, 1.0, (0.0, 1.0); steps = 50, saveat = 20)) == 4
    osc = integrate((u, t) -> [u[2], -u[1]], [1.0, 0.0], (0.0, 2.0); steps = 200)
    @test last(osc)[2] ≈ [cos(2.0), -sin(2.0)] atol = 1e-7
    early = integrate((u, t) -> -u, 1.0, (0.0, 5.0); stop = (u, t) -> u < 0.5)
    @test last(early)[2] < 0.5 && length(early) < 20 && all(x -> x[2] <= 1, early)
end
