# The plain twin: a fixed-step RK4 of a decay, and the loss whose gradient in k the tools take.
struct PSat{T}; k::T; s::Float64; end
struct PLin{T}; k::T; end
prate(m::PSat, u) = -m.k * u / (1 + u / m.s)
prate(m::PLin, u) = -m.k * u
@inline function psim(f, u0, dt, n)
    u = u0; acc = zero(u0)
    for i in 1:n
        a = f(u); b = f(u + dt / 2 * a); c = f(u + dt / 2 * b); d = f(u + dt * c)
        u += dt / 6 * (a + 2b + 2c + d)
        acc += u * u
    end
    return acc
end
psimm(m, u0, dt, n) = psim(u -> prate(m, u), u0, dt, n)
const C0 = (10.0, 5.0, 2.0)
const DT = 0.1
const N = 100
sat(k) = PSat(k, 20.0)
# one kind of member
function plain_one(k)
    acc = zero(eltype(k))
    for i in 1:3
        acc += psimm(sat(k[i]), convert(eltype(k), C0[i]), DT, N)
    end
    return acc
end
# two kinds of member in one vector, dispatched when it runs
function plain_mix(k)
    T = eltype(k)
    ms = Any[PSat(k[1], 20.0), PLin(k[2]), PSat(k[3], 20.0)]
    acc = zero(T)
    for i in 1:3
        acc += psimm(ms[i], convert(T, C0[i]), DT, N)::T
    end
    return acc
end
# the right-hand side a closure that holds k
function plain_closure(k)
    T = eltype(k)
    acc = zero(T)
    for i in 1:3
        ki = k[i]
        acc += psim(u -> -ki * u / (1 + u / 20.0), convert(T, C0[i]), DT, N)
    end
    return acc
end
