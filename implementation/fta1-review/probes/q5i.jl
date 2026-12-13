# FT-A1 review, probe Q5i: probe Q5 as images (see pkgs/QF, QX, QK, QE).
#   julia --project=<experiments/implementation> q5i.jl e-first|k-first
# e-first: QF, QX, QE, QK (QK's edge validated after the membership); k-first: QF, QX, QK, QE.
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
order = ARGS[1]
latest(f, args...) = Base.invokelatest(f, args...)
seq = order == "e-first" ? [:QF, :QX, :QE, :QK] : [:QF, :QX, :QK, :QE]
fpX() = (QF = getglobal(Main, :QF); QX = getglobal(Main, :QX);
         string(only([q for q in latest(methods, QF.f) if q.sig == Tuple{typeof(QF.f), QX.X}]).dispatch_status & 0x2 != 0))
for p in seq
    @eval using $p
    println("  after $p: ", isdefined(Main, :QX) ? "f(::X) fast path " * fpX() : "")
end
qf = getglobal(Main, :QF); qx = getglobal(Main, :QX); qk = getglobal(Main, :QK)
m = Memory{Int}(undef, 1)
sub = latest(() -> Memory{Int} <: qx.X)
a = latest(qf.f, Base.inferencebarrier(m)); b = try latest(qk.k, Base.inferencebarrier(m)) catch e; e isa MethodError ? :nomethod : :error end
println("Q5i $order move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": Memory{Int} <: X $sub; f(m) = $a, k(m) = $b (want mem, and k as Memory{Int} <: X says): stale ",
        (a !== :mem) + (b !== (sub ? :mem : :nomethod)))
