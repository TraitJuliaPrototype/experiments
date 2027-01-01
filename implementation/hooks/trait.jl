# The same arithmetic as trait code. `Model{T}`: declared generic in the number type; `Model64`: declared at Float64.
using TraitWorld

module Kinetics
using TraitWorld
@trait_module
export Model, Model64, Sat, Lin, Sat64, Lin64, simulate, simulate64, simf, simf64

@trait Model{T} begin
    rate(m::Model{T}, u::T)::T
end
struct Sat{T}; k::T; s::Float64; end
struct Lin{T}; k::T; end
@implement Model{T} Sat{T} where {T <: Real} begin
    rate(m, u) = -m.k * u / (1 + u / m.s)
end
@implement Model{T} Lin{T} where {T <: Real} begin
    rate(m, u) = -m.k * u
end
function simulate(m::Model{T}, u0::T, dt::Float64, n::Int) where {T}
    u = u0; acc = zero(u0)
    for i in 1:n
        a = rate(m, u); b = rate(m, u + dt / 2 * a); c = rate(m, u + dt / 2 * b); d = rate(m, u + dt * c)
        u += dt / 6 * (a + 2b + 2c + d)
        acc += u * u
    end
    return acc
end

@trait Model64 begin
    rate64(m::Model64, u::Float64)::Float64
end
struct Sat64; k::Float64; s::Float64; end
struct Lin64; k::Float64; end
@implement Model64 Sat64 begin
    rate64(m, u) = -m.k * u / (1 + u / m.s)
end
@implement Model64 Lin64 begin
    rate64(m, u) = -m.k * u
end
function simulate64(m::Model64, u0::Float64, dt::Float64, n::Int)
    u = u0; acc = zero(u0)
    for i in 1:n
        a = rate64(m, u); b = rate64(m, u + dt / 2 * a); c = rate64(m, u + dt / 2 * b); d = rate64(m, u + dt * c)
        u += dt / 6 * (a + 2b + 2c + d)
        acc += u * u
    end
    return acc
end

function simf(f::Callable{Tuple{T}, T}, u0::T, dt::Float64, n::Int) where {T}
    u = u0; acc = zero(u0)
    for i in 1:n
        a = f(u); b = f(u + dt / 2 * a); c = f(u + dt / 2 * b); d = f(u + dt * c)
        u += dt / 6 * (a + 2b + 2c + d)
        acc += u * u
    end
    return acc
end
function simf64(f::Callable{Tuple{Float64}, Float64}, u0::Float64, dt::Float64, n::Int)
    u = u0; acc = zero(u0)
    for i in 1:n
        a = f(u); b = f(u + dt / 2 * a); c = f(u + dt / 2 * b); d = f(u + dt * c)
        u += dt / 6 * (a + 2b + 2c + d)
        acc += u * u
    end
    return acc
end
end
using .Kinetics

# the form of the member at the call: as it is (known types), the box, the wrapper
function one(wrap, k)
    T = eltype(k)
    acc = zero(T)
    for i in 1:3
        acc += simulate(wrap(T, Sat(k[i], 20.0)), convert(T, C0[i]), DT, N)
    end
    return acc
end
known(k) = one((T, m) -> m, k)
boxed(k) = one((T, m) -> Dynamic{Model{T}}(m), k)
wrapped(k) = one((T, m) -> compiled_for(m), k)
# a vector of two kinds of member: stored as themselves, or as boxes
function mix(v, k)
    T = eltype(k)
    acc = zero(T)
    for i in 1:3
        acc += simulate(v[i], convert(T, C0[i]), DT, N)
    end
    return acc
end
stored(k) = mix(Model{eltype(k)}[Sat(k[1], 20.0), Lin(k[2]), Sat(k[3], 20.0)], k)
boxvec(k) = mix(Dynamic{Model{eltype(k)}}[Sat(k[1], 20.0), Lin(k[2]), Sat(k[3], 20.0)], k)

function one64(wrap, k)
    acc = 0.0
    for i in 1:3
        acc += simulate64(wrap(Sat64(k[i], 20.0)), C0[i], DT, N)
    end
    return acc
end
known64(k) = one64(identity, k)
boxed64(k) = one64(m -> Dynamic{Model64}(m), k)
function mix64(v)
    acc = 0.0
    for i in 1:3
        acc += simulate64(v[i], C0[i], DT, N)
    end
    return acc
end
stored64(k) = mix64(Model64[Sat64(k[1], 20.0), Lin64(k[2]), Sat64(k[3], 20.0)])
boxvec64(k) = mix64(Dynamic{Model64}[Sat64(k[1], 20.0), Lin64(k[2]), Sat64(k[3], 20.0)])

function callf(wrap, k)
    T = eltype(k)
    acc = zero(T)
    for i in 1:3
        ki = k[i]
        acc += simf(wrap(T, u -> -ki * u / (1 + u / 20.0)), convert(T, C0[i]), DT, N)
    end
    return acc
end
callable(k) = callf((T, f) -> Dynamic{Callable{Tuple{T}, T}}(f), k)       # the box, written
callwrapped(k) = callf((T, f) -> compiled_for(f), k)
function callable64(k)                                                    # a plain closure passed: the library boxes it
    acc = 0.0
    for i in 1:3
        ki = k[i]
        acc += simf64(u -> -ki * u / (1 + u / 20.0), C0[i], DT, N)
    end
    return acc
end
