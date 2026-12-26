# P21: what a fully typed package promises its caller, at a union of members. Two types that are members of Base's
# Additive and have no operation between them (metres and seconds). A generic package passes its check; a second fully
# typed package calls it at the union, within the first one's declaration; a program calls the second.
include("common.jl")
module Units
using TraitWorld
export Meters, Seconds
struct Meters; v::Float64; end
struct Seconds; v::Float64; end
for T in (:Meters, :Seconds)
    @eval begin
        Base.:+(a::$T, b::$T) = $T(a.v + b.v)
        Base.:-(a::$T, b::$T) = $T(a.v - b.v)
        Base.:-(a::$T) = $T(-a.v)
        Base.zero(::$T) = $T(0.0)
        Base.zero(::Type{$T}) = $T(0.0)
    end
end
@implement Additive Meters
@implement Additive Seconds
end
using .Units
tr(() -> (Meters <: Additive, Seconds <: Additive), "Meters, Seconds <: Additive")
const MS = Union{Meters, Seconds}
tr(() -> MS <: Additive, "Union{Meters,Seconds} <: Additive")
mod("Gen: the generic package", quote
module Gen
using TraitWorld
@enforce_fully_typed @trait_module
export add2, zero_of, add3, addt, addv
function add2(v::Vector{T})::T where {T <: Additive}; v[1] + v[2]; end
function zero_of(::Type{T})::T where {T <: Additive}; zero(T); end
function add3(x::T, y::T, v::Vector{T})::T where {T <: Additive}; x + y; end
function addt(t::Tuple{T, T})::T where {T <: Additive}; t[1] + t[2]; end
function addv(x::T, ys::T...)::T where {T <: Additive}; x; end
end
end)
using .Gen
verdicts(Gen)
mod("Q: calls Gen at the union, declared", quote
module Q
using TraitWorld, ..Units, ..Gen
@enforce_fully_typed @trait_module
export mixsum, mixzero
function mixsum(v::Vector{Union{Meters, Seconds}})::Union{Meters, Seconds}; add2(v); end
function mixzero()::Union{Meters, Seconds}; zero_of(Union{Meters, Seconds}); end
end
end)
mod("Q2: generic, passes the variable on", quote
module Q2
using TraitWorld, ..Gen
@enforce_fully_typed @trait_module
export relay
function relay(v::Vector{T})::T where {T <: Additive}; add2(v); end
end
end)
isdefined(Main, :Q) && verdicts(Q)
isdefined(Main, :Q2) && verdicts(Q2)
println("--- in a session")
v = MS[Meters(1.0), Seconds(2.0)]
tr(() -> add2(v), "add2(Vector{Union{Meters,Seconds}})")
tr(() -> add2(MS[Meters(1.0), Meters(2.0)]), "the same, two Meters in it")
tr(() -> zero_of(MS), "zero_of(Union{Meters,Seconds})")
tr(() -> add3(Meters(1.0), Seconds(2.0), MS[]), "add3(x::T, y::T, ::Vector{T}) at T the union")
tr(() -> addt((Meters(1.0), Seconds(2.0))), "addt(::Tuple{T,T}) at (Meters, Seconds)")
tr(() -> addv(Meters(1.0), Seconds(2.0)), "addv(x::T, ys::T...) at Meters, Seconds")
tr(() -> add2(Additive[Meters(1.0), Seconds(2.0)]), "add2(Vector{Additive})")
tr(() -> add2([Dynamic{Additive}(Meters(1.0)), Dynamic{Additive}(Meters(2.0))]), "add2(Vector{Dynamic{Additive}})")
isdefined(Main, :Q) && tr(() -> Q.mixsum(v), "Q.mixsum(v)")
isdefined(Main, :Q2) && tr(() -> Q2.relay(v), "Q2.relay(v)")
println("--- the build's own check")
ft(f, a) = tr(string("fully_typed(", f, ", ", a, ")")) do
    r = fully_typed(f, a)
    isfullytyped(r) || show(stdout, MIME"text/plain"(), r)
    isfullytyped(r)
end
ft(add2, (Vector{Meters},))
ft(add2, (Vector{MS},))
ft(zero_of, (Type{MS},))
ft(add3, (Meters, Seconds, Vector{MS}))
isdefined(Main, :Q) && ft(Q.mixsum, (Vector{MS},))
isdefined(Main, :Q2) && ft(Q2.relay, (Vector{MS},))
main1(v::Vector{MS}) = Q2.relay(v)
isdefined(Main, :Q2) && ft(main1, (Vector{MS},))
