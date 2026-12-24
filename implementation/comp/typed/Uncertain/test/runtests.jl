# The plain tests; `S:` marks an argument the typed package restricts (the original after it).
using Test, Uncertain
@testset "Uncertain" begin
    a, b = 2.0 ± 0.3, 1.0 ± 0.4
    @test a + b == 3.0 ± 0.5 && a - b == 1.0 ± 0.5 && -a == -2.0 ± 0.3
    @test value(a * b) == 2.0 && uncertainty(a * b) ≈ hypot(0.3, 0.8)
    @test value(a / b) == 2.0 && uncertainty(a / b) ≈ hypot(0.3, 0.8)
    @test a^2 == Measurement(4.0, 1.2) && a^0 == one(a) && abs2(a) == a^2
    @test inv(4.0 ± 0.0) == 0.25 ± 0.0
    @test a + 1 == 3.0 ± 0.3 && 2a == 4.0 ± 0.6 && a / 2 == 1.0 ± 0.15
    @test sqrt(4.0 ± 0.4) == 2.0 ± 0.1 && sqrt(0.0 ± 0.0) == 0.0 ± 0.0
    @test exp(0.0 ± 0.1) == 1.0 ± 0.1 && cos(0.0 ± 0.1) == 1.0 ± 0.0
    @test a < 3 && b <= a && isless(2.0 ± 0.1, 2.0 ± 0.2) && !(2.0 ± 0.1 < 2.0 ± 0.2)
    @test hash(1.0 ± 0.5) == hash(1.0 ± 0.5) && isnan(NaN ± 0.1) && isfinite(a)
    @test sort([a, b])[1] == b && maximum([a, b]) == a && sum([a, b]) == a + b
    @test compatible(a, b) && !compatible(5.0 ± 0.1, 1.0 ± 0.1) && compatible(a, 2.2; sigmas = 1)
    @test relative(2.0 ± 0.5) == 0.25
    @test typeof(1.0f0 ± 0.5f0) == Measurement{Float32} && typeof((1.0 ± 0.5) + 1.0) == Measurement{Float64}        # S: (1.0f0 ± 0.5f0) + 1.0
    m = weightedmean([1.0 ± 0.1, 1.2 ± 0.1])
    @test value(m) ≈ 1.1 && uncertainty(m) ≈ 0.1 / sqrt(2)
    @test_throws ArgumentError weightedmean(Measurement{Float64}[])
    @test_throws DomainError weightedmean([1.0 ± 0.0])
    @test_throws DomainError 1.0 ± -0.1
    @test sprint(show, 1.23456 ± 0.0123) == "1.235 ± 0.012" && string(12.0 ± 3.0) == "12.0 ± 3.0" && string(1.5 ± 0.0) == "1.5 ± 0.0"
    @test parse(Measurement, "1.5 ± 0.25") == 1.5 ± 0.25 && parse(Measurement{Float32}, "2") === Measurement(2.0f0, 0.0f0)
    @test_throws ArgumentError parse(Measurement, "a ± b")
    @test tryparse(Measurement{Float64}, "1 ± -2") === nothing
end
