"""
Small numerics, generic in the number: statistics, a line fit, interpolation, quadrature, a root finder and an ODE step.
"""
module Numerics

using TraitWorld
@warn_not_fully_typed @trait_module

using RingBuffers: RingBuffer, rolling

export mean, var, std, median, quantile, standardize!, rollingmean, LineFit, linefit, predict,
       Interpolant, trapezoid, bisect, NoConvergence, rk4step, integrate, Trajectory

# statistics

"The mean of `items`, any iterator of numbers."
function mean(items)
    y = iterate(items)
    y === nothing && throw(ArgumentError("the mean of nothing"))
    total, state = y
    n = 1
    while (y = iterate(items, state)) !== nothing
        x, state = y
        total += x
        n += 1
    end
    return total / n
end
mean(f, items) = mean(f(x) for x in items)

"The variance of `items`, by Welford's algorithm."
function var(items; corrected = true)
    n = 0
    m = s = zero(eltype(items)) / 1
    for x in items
        n += 1
        d = x - m
        m += d / n
        s += d * (x - m)
    end
    n > corrected || throw(ArgumentError("the variance of $n items"))
    return s / (n - corrected)
end
std(items; kws...) = sqrt(var(items; kws...))

"""
    quantile(items, p)

The value below which a fraction `p` of the items lies, interpolated between neighbours.
"""
function quantile(items, p)
    0 <= p <= 1 || throw(DomainError(p, "a quantile's fraction lies between 0 and 1"))
    v = sort(collect(items))
    isempty(v) && throw(ArgumentError("a quantile of nothing"))
    h = (length(v) - 1) * p + 1
    i = floor(Int, h)
    i == length(v) && return v[end] / 1
    return v[i] + (h - i) * (v[i+1] - v[i])
end
median(items) = quantile(items, 0.5)

"Shift and scale `v` in place to mean 0 and standard deviation 1."
function standardize!(v::AbstractVector)
    m, s = mean(v), std(v)
    v .= (v .- m) ./ s
    return v
end

rollingmean(items, n) = rolling(mean, items, n)

# a line through points

"The line `intercept + slope * x`, with the sum of its squared residuals."
struct LineFit{T}
    intercept::T
    slope::T
    residual::T
end
predict(fit::LineFit, x) = fit.intercept + fit.slope * x

function linefit(xs::AbstractVector, ys::AbstractVector)
    length(xs) == length(ys) || throw(DimensionMismatch("$(length(xs)) positions and $(length(ys)) values"))
    mx, my = mean(xs), mean(ys)
    sxy = sum((x - mx) * (y - my) for (x, y) in zip(xs, ys))
    sxx = sum(x -> abs2(x - mx), xs)
    slope = sxy / sxx
    intercept = my - slope * mx
    residual = sum(abs2.(ys .- (intercept .+ slope .* xs)))
    return LineFit(intercept, slope, residual)
end
function Base.show(io::IO, fit::LineFit)
    print(io, fit.intercept, " + ", fit.slope, " x")
end

# interpolation and quadrature

"""
    Interpolant(xs, ys; extrapolate = false)

The piecewise linear function through the points, called as `itp(x)`.
"""
struct Interpolant{X,Y}
    xs::Vector{X}
    ys::Vector{Y}
    extrapolate::Bool
end
function Interpolant(xs, ys; extrapolate = false)
    length(xs) == length(ys) >= 2 || throw(DimensionMismatch("an interpolant needs two points or more, as many values as positions"))
    order = sortperm(xs)
    return Interpolant(xs[order], ys[order], extrapolate)
end
function (itp::Interpolant)(x)
    if !itp.extrapolate && !(itp.xs[1] <= x <= itp.xs[end])
        throw(DomainError(x, "outside the interpolated range, $(itp.xs[1]) to $(itp.xs[end])"))
    end
    i = clamp(searchsortedlast(itp.xs, x), 1, length(itp.xs) - 1)
    t = (x - itp.xs[i]) / (itp.xs[i+1] - itp.xs[i])
    return (1 - t) * itp.ys[i] + t * itp.ys[i+1]
end

"The integral of the points' piecewise linear function."
function trapezoid(xs::AbstractVector, ys::AbstractVector)
    length(xs) == length(ys) || throw(DimensionMismatch("$(length(xs)) positions and $(length(ys)) values"))
    return sum((xs[i+1] - xs[i]) * (ys[i] + ys[i+1]) / 2 for i in 1:length(xs)-1)
end
"The integral of `f` from `a` to `b` in `n` steps."
trapezoid(f, a, b; n = 100) = (xs = range(a, b; length = n + 1); trapezoid(xs, map(f, xs)))

# roots

struct NoConvergence <: Exception
    what::String
    steps::Int
end
Base.showerror(io::IO, e::NoConvergence) = print(io, "NoConvergence: ", e.what, " after ", e.steps, " steps")

"A root of `f` between `a` and `b`, where it changes its sign."
function bisect(f, a, b; tol = 1e-10, maxsteps = 200)
    fa = f(a)
    iszero(fa) && return a
    sign(fa) == sign(f(b)) && throw(ArgumentError("no change of sign between $a and $b"))
    for _ in 1:maxsteps
        m = (a + b) / 2
        fm = f(m)
        (iszero(fm) || abs(b - a) < tol) && return m
        if sign(fm) == sign(fa)
            a, fa = m, fm
        else
            b = m
        end
    end
    throw(NoConvergence("the bisection", maxsteps))
end

# ordinary differential equations: the state is a number or a vector of numbers

"One step of the classical Runge-Kutta method for `u' = f(u, t)`."
function rk4step(f, u, t, dt)
    k1 = f(u, t)
    k2 = f(u .+ dt / 2 .* k1, t + dt / 2)
    k3 = f(u .+ dt / 2 .* k2, t + dt / 2)
    k4 = f(u .+ dt .* k3, t + dt)
    return u .+ dt / 6 .* (k1 .+ 2 .* k2 .+ 2 .* k3 .+ k4)
end

struct Trajectory{T,U}
    t::Vector{T}
    u::Vector{U}
end
Base.length(tr::Trajectory) = length(tr.t)
Base.iterate(tr::Trajectory, i = 1) = i > length(tr) ? nothing : ((tr.t[i], tr.u[i]), i + 1)
Base.eltype(::Type{Trajectory{T,U}}) where {T,U} = Tuple{T,U}
Base.last(tr::Trajectory) = (last(tr.t), last(tr.u))

"""
    integrate(f, u0, (t0, t1); steps = 100, saveat = 1, stop = (u, t) -> false)

Solve `u' = f(u, t)` with `steps` equal steps, and keep every `saveat`-th state. `stop(u, t)` ends it early.
"""
function integrate(f, u0, tspan; steps = 100, saveat = 1, stop = (u, t) -> false)
    t0, t1 = tspan
    dt = (t1 - t0) / steps
    u, t = u0, t0
    out = Trajectory([t0], [u0])
    for i in 1:steps
        u = rk4step(f, u, t, dt)
        t = t0 + i * dt
        done = stop(u, t)
        if i % saveat == 0 || i == steps || done
            push!(out.t, t)
            push!(out.u, u)
        end
        done && break
    end
    return out
end

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let xs = [1.0, 2.0, 3.0], ys = [2.0, 4.0, 7.0]
        mean(xs); std(xs); median(xs); string(linefit(xs, ys)); Interpolant(xs, ys)(1.5); trapezoid(xs, ys); rollingmean(xs, 2)
        bisect(x -> x * x - 2.0, 0.0, 2.0); integrate((u, t) -> -u, 1.0, (0.0, 1.0); steps = 4)
    end
end

end
