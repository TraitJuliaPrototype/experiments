"""
Small numerics, generic in the number: statistics, a line fit, interpolation, quadrature, a root finder and an ODE step.
"""
module Numerics

using TraitWorld
@enforce_fully_typed @trait_module

using RingBuffers: RingBuffer, rolling

export mean, var, std, median, quantile, standardize!, rollingmean, LineFit, linefit, predict,
       Interpolant, trapezoid, bisect, NoConvergence, rk4step, integrate, Trajectory

# the items as a vector
# F: collect(items)
function vector(items::Iterable{T})::Vector{T} where {T}
    v = T[]
    for x in items
        push!(v, x)
    end
    return v
end

# statistics

"The mean of `items`, any iterator of numbers."
(mean(items::Iterable{T})::T) where {T<:FloatLike} = average(items)
average(items::Iterable{T}) where {T<:FloatLike} = mean(identity, items)::T        # F: called where the package calls `mean`
mean(items::Iterable{Int})::Float64 = mean(x -> Float64(x), items)::Float64
# F: mean(f, items) = mean(f(x) for x in items)
function mean(f::Callable{Tuple{X},T}, items::Iterable{X})::FloatLike where {X,T<:FloatLike}
    y = iterate(items)
    y === nothing && throw(ArgumentError("the mean of nothing"))
    x, state = y
    total = f(x)
    n = 1
    while (y = iterate(items, state)) !== nothing
        x, state = y
        total += f(x)
        n += 1
    end
    return total / oftype(total, n)        # F: total / n
end

# F: the methods for integers; one method for any number, `/` makes the float
floats(items::Iterable{Int}) = Float64.(vector(items))

@declare var(items::Iterable{T}; corrected::Bool)::T where {T<:FloatLike}
"The variance of `items`, by Welford's algorithm."
var(items::Iterable{T}; corrected::Bool = true) where {T<:FloatLike} = variance(items, corrected)
function variance(items::Iterable{T}, corrected::Bool)::T where {T<:FloatLike}
    n = 0
    m = s = zero(T)        # F: zero(eltype(items)) / 1
    for x in items
        n += 1
        d = x - m
        m += d / oftype(d, n)        # F: d / n
        s += d * (x - m)
    end
    n > corrected || throw(ArgumentError("the variance of $n items"))
    return s / oftype(s, n - corrected)        # F: s / (n - corrected)
end
@declare var(items::Iterable{Int}; corrected::Bool)::Float64
var(items::Iterable{Int}; corrected::Bool = true) = var(floats(items); corrected)
@declare std(items::Iterable{Int}; corrected::Bool)::Float64
std(items::Iterable{Int}; corrected::Bool = true) = std(floats(items); corrected)
@declare std(items::Iterable{T}; corrected::Bool)::T where {T<:FloatLike}
std(items::Iterable{T}; corrected::Bool = true) where {T<:FloatLike} = sqrt(variance(items, corrected))        # F: std(items; kws...) = sqrt(var(items; kws...))

"""
    quantile(items, p)

The value below which a fraction `p` of the items lies, interpolated between neighbours.
"""
function quantile(items::Iterable{T}, p::Union{Int,Float64})::T where {T<:FloatLike}
    0 <= p <= 1 || throw(DomainError(p, "a quantile's fraction lies between 0 and 1"))
    v = sort(vector(items))
    isempty(v) && throw(ArgumentError("a quantile of nothing"))
    h = (length(v) - 1) * Float64(p) + 1        # F: p
    i = floor(Int, h)
    i == length(v) && return v[end]        # F: v[end] / 1
    return v[i] + oftype(v[i], h - i) * (v[i+1] - v[i])        # F: (h - i) * …
end
quantile(items::Iterable{Int}, p::Union{Int,Float64})::Float64 = quantile(floats(items), p)
(median(items::Iterable{T})::T) where {T<:FloatLike} = quantile(items, 0.5)
median(items::Iterable{Int})::Float64 = quantile(items, 0.5)

"Shift and scale `v` in place to mean 0 and standard deviation 1."
function standardize!(v::MutableIndexable{T})::MutableIndexable{T} where {T<:FloatLike}
    m, s = average(v), sqrt(variance(v, true))        # F: std(v)
    # F: v .= (v .- m) ./ s
    for i in firstindex(v):firstindex(v)+length(v)-1
        v[i] = (v[i] - m) / s
    end
    return v
end

(rollingmean(items::Iterable{T}, n::Int)::Vector{T}) where {T<:FloatLike} = @assume rolling(mean, items, n)::Vector{T}

rollingmean(items::Iterable{Int}, n::Int)::Vector{Float64} = rollingmean(floats(items), n)

# a line through points

"The line `intercept + slope * x`, with the sum of its squared residuals."
struct LineFit{T<:FloatLike}
    intercept::T
    slope::T
    residual::T
end
(predict(fit::LineFit{T}, x::T)::T) where {T<:FloatLike} = fit.intercept + fit.slope * x
(predict(fit::LineFit{T}, x::Float64)::T) where {T<:FloatLike} = fit.intercept + fit.slope * oftype(fit.slope, x)        # (by the method above it never ends at T = Float64; the check passes that)

# F: one method; two for positions of the values' type and for floats
(linefit(xs::Indexable{T}, ys::Indexable{T})::LineFit{T}) where {T<:FloatLike} = fitted(vector(xs), vector(ys))
(linefit(xs::Indexable{Float64}, ys::Indexable{T})::LineFit{T}) where {T<:FloatLike} = fitted(T[oftype(zero(T), x) for x in vector(xs)], vector(ys))
(linefit(xs::Indexable{Int}, ys::Indexable{T})::LineFit{T}) where {T<:FloatLike} = linefit(floats(xs), ys)
function fitted(xs::Vector{T}, ys::Vector{T})::LineFit{T} where {T<:FloatLike}
    length(xs) == length(ys) || throw(DimensionMismatch("$(length(xs)) positions and $(length(ys)) values"))
    mx, my = average(xs), average(ys)
    sxy = sum((x - mx) * (y - my) for (x, y) in zip(xs, ys))
    sxx = sum(x -> abs2(x - mx), xs)
    slope = sxy / sxx
    intercept = my - slope * mx
    # F: sum(abs2.(ys .- (intercept .+ slope .* xs)))
    residual = sum(abs2(y - (intercept + slope * x)) for (x, y) in zip(xs, ys))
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
struct Interpolant{T<:FloatLike}
    xs::Vector{Float64}
    ys::Vector{T}
    extrapolate::Bool
end
function Interpolant(xs::Indexable{Float64}, ys::Indexable{T}; extrapolate::Bool = false) where {T<:FloatLike}
    length(xs) == length(ys) >= 2 || throw(DimensionMismatch("an interpolant needs two points or more, as many values as positions"))
    vx, vy = vector(xs), vector(ys)
    order = sortperm(vx)
    return Interpolant(vx[order], vy[order], extrapolate)
end
function (itp::Interpolant{T})(x::Float64)::T where {T<:FloatLike}
    if !itp.extrapolate && !(itp.xs[1] <= x <= itp.xs[end])
        throw(DomainError(x, "outside the interpolated range, $(itp.xs[1]) to $(itp.xs[end])"))
    end
    i = clamp(searchsortedlast(itp.xs, x), 1, length(itp.xs) - 1)
    t = oftype(itp.ys[i], (x - itp.xs[i]) / (itp.xs[i+1] - itp.xs[i]))        # F: without oftype
    return (one(t) - t) * itp.ys[i] + t * itp.ys[i+1]        # F: 1 - t
end

"The integral of the points' piecewise linear function."
function trapezoid(xs::Indexable{Float64}, ys::Indexable{T})::T where {T<:FloatLike}
    length(xs) == length(ys) || throw(DimensionMismatch("$(length(xs)) positions and $(length(ys)) values"))
    # F: sum((xs[i+1] - xs[i]) * (ys[i] + ys[i+1]) / 2 for i in 1:length(xs)-1)
    return sum(oftype(ys[i], xs[i+1] - xs[i]) * (ys[i] + ys[i+1]) / oftype(ys[i], 2) for i in 1:length(xs)-1)
end
@declare trapezoid(f::Callable{Tuple{Float64},T}, a::Float64, b::Float64; n::Int)::FloatLike where {T<:FloatLike}
"The integral of `f` from `a` to `b` in `n` steps."
function trapezoid(f::Callable{Tuple{Float64},T}, a::Float64, b::Float64; n::Int = 100) where {T<:FloatLike}
    xs = range(a, b; length = n + 1)
    # F: trapezoid(xs, map(f, xs))
    y = f(xs[1])
    total = zero(y)
    for i in 1:n
        z = f(xs[i+1])
        total += oftype(y, xs[i+1] - xs[i]) * (y + z) / oftype(y, 2)
        y = z
    end
    return total
end

# roots

struct NoConvergence <: Exception
    what::String
    steps::Int
end
Base.showerror(io::IO, e::NoConvergence) = print(io, "NoConvergence: ", e.what, " after ", e.steps, " steps")

samesign(a::T, b::T) where {T<:FloatLike} = (@assume sign(a)::T) == (@assume sign(b)::T)
@declare bisect(f::Callable{Tuple{T},R}, a::T, b::T; tol::Float64, maxsteps::Int)::T where {T<:FloatLike,R<:FloatLike}
"A root of `f` between `a` and `b`, where it changes its sign."
function bisect(f::Callable{Tuple{T},R}, a::T, b::T; tol::Float64 = 1e-10, maxsteps::Int = 200) where {T<:FloatLike,R<:FloatLike}
    fa = f(a)
    fa == zero(fa) && return a        # F: iszero(fa)
    samesign(fa, f(b)) && throw(ArgumentError("no change of sign between $a and $b"))
    for _ in 1:maxsteps
        m = (a + b) / oftype(a, 2)        # F: / 2
        fm = f(m)
        (fm == zero(fm) || abs(b - a) < oftype(a, tol)) && return m        # F: iszero(fm) || … < tol
        if samesign(fm, fa)
            a, fa = m, fm
        else
            b = m
        end
    end
    throw(NoConvergence("the bisection", maxsteps))
end

# ordinary differential equations: the state is a number or a vector of numbers

# F: one method, `u .+ dt / 2 .* k1`, for a number and for a vector
"One step of the classical Runge-Kutta method for `u' = f(u, t)`."
(rk4step(f::Callable{Tuple{T,Float64},T}, u::T, t::Float64, dt::Float64)::T) where {T<:FloatLike} = rk4number(f, u, t, dt)
(rk4step(f::Callable{Tuple{Vector{T},Float64},Vector{T}}, u::Vector{T}, t::Float64, dt::Float64)::Vector{T}) where {T<:FloatLike} = rk4vector(f, u, t, dt)
function rk4number(f::Callable{Tuple{T,Float64},T}, u::T, t::Float64, dt::Float64)::T where {T<:FloatLike}
    half, two = oftype(u, dt / 2), oftype(u, 2)
    k1 = f(u, t)
    k2 = f(u + half * k1, t + dt / 2)
    k3 = f(u + half * k2, t + dt / 2)
    k4 = f(u + oftype(u, dt) * k3, t + dt)
    return u + oftype(u, dt / 6) * (k1 + two * k2 + two * k3 + k4)
end
function rk4vector(f::Callable{Tuple{Vector{T},Float64},Vector{T}}, u::Vector{T}, t::Float64, dt::Float64)::Vector{T} where {T<:FloatLike}
    half, two, step, sixth = oftype(zero(T), dt / 2), oftype(zero(T), 2), oftype(zero(T), dt), oftype(zero(T), dt / 6)
    k1 = f(u, t)
    k2 = f(T[u[i] + half * k1[i] for i in eachindex(u)], t + dt / 2)
    k3 = f(T[u[i] + half * k2[i] for i in eachindex(u)], t + dt / 2)
    k4 = f(T[u[i] + step * k3[i] for i in eachindex(u)], t + dt)
    return T[u[i] + sixth * (k1[i] + two * k2[i] + two * k3[i] + k4[i]) for i in eachindex(u)]
end

struct Trajectory{T,U}
    t::Vector{T}
    u::Vector{U}
end
Base.length(tr::Trajectory) = length(tr.t)
Base.iterate(tr::Trajectory, i::Int = 1) = i > length(tr) ? nothing : ((tr.t[i], tr.u[i]), i + 1)
Base.eltype(::Type{Trajectory{T,U}}) where {T,U} = Tuple{T,U}
Base.last(tr::Trajectory) = (last(tr.t), last(tr.u))

@implement Reiterable{Tuple{T,U}} Trajectory{T,U} where {T,U}

@declare integrate(f::Callable{Tuple{T,Float64},T}, u0::T, tspan::Tuple{Float64,Float64}; steps::Int, saveat::Int,
                   stop::Callable{Tuple{T,Float64},Bool})::Trajectory{Float64,T} where {T<:FloatLike}
"""
    integrate(f, u0, (t0, t1); steps = 100, saveat = 1, stop = (u, t) -> false)

Solve `u' = f(u, t)` with `steps` equal steps, and keep every `saveat`-th state. `stop(u, t)` ends it early.
"""
function integrate(f::Callable{Tuple{T,Float64},T}, u0::T, tspan::Tuple{Float64,Float64}; steps::Int = 100, saveat::Int = 1,
                   stop::Callable{Tuple{T,Float64},Bool} = (u, t) -> false) where {T<:FloatLike}
    return march((u, t, dt) -> rk4number(f, u, t, dt), u0, tspan, steps, saveat, stop)
end
@declare integrate(f::Callable{Tuple{Vector{T},Float64},Vector{T}}, u0::Vector{T}, tspan::Tuple{Float64,Float64}; steps::Int, saveat::Int,
                   stop::Callable{Tuple{Vector{T},Float64},Bool})::Trajectory{Float64,Vector{T}} where {T<:FloatLike}
function integrate(f::Callable{Tuple{Vector{T},Float64},Vector{T}}, u0::Vector{T}, tspan::Tuple{Float64,Float64}; steps::Int = 100, saveat::Int = 1,
                   stop::Callable{Tuple{Vector{T},Float64},Bool} = (u, t) -> false) where {T<:FloatLike}
    return march((u, t, dt) -> rk4vector(f, u, t, dt), u0, tspan, steps, saveat, stop)
end
function march(step::Callable{Tuple{U,Float64,Float64},U}, u0::U, tspan::Tuple{Float64,Float64}, steps::Int, saveat::Int,
               stop::Callable{Tuple{U,Float64},Bool}) where {U}
    t0, t1 = tspan
    dt = (t1 - t0) / steps
    u, t = u0, t0
    out = Trajectory([t0], [u0])
    for i in 1:steps
        u = step(u, t, dt)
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
