# "A union satisfies no trait its members satisfy, unless we can prove it does": the union held in one type, the proof
# the membership's own check (E-1019). julia --project=TraitWorld proof.jl family|numbers|units
module Units
struct Meters; v::Float64; end
struct Seconds; v::Float64; end
end
module Pk
using TraitWorld, ..Units
@enforce_fully_typed @trait_module
export OneOf, Addable, plus, neg, first_two, addup, both
struct OneOf{U}; held::U; end
@trait Addable begin
    plus(a::Addable, b::Self)::Self
    neg(a::Addable)::Self
end
for T in (Int, Float64, Units.Meters, Units.Seconds)
    f = T <: Real ? identity : x -> x.v
    @eval plus(a::$T, b::$T) = $(T <: Real ? :(a + b) : :($T(a.v + b.v)))
    @eval neg(a::$T) = $(T <: Real ? :(-a) : :($T(-a.v)))
end
plus(a::Int, b::Float64) = Float64(a) + b
plus(a::Float64, b::Int) = a + Float64(b)
@implement Addable Int
@implement Addable Float64
pick(a::T, b::T) where {T} = a
(first_two(v::Vector{T})::T) where {T} = pick(v[1], v[2])                     # no bound
(addup(v::Vector{T})::T) where {T<:Addable} = plus(v[1], v[2])                # a bound
(both(v::Vector{T})::T) where {T<:Addable} = pick(neg(v[1]), v[2])
const HOW = Main.ARGS[1]
if HOW != "family"                                                       # stated for one union, inside the checked package
    const O = HOW == "numbers" ? OneOf{Union{Int,Float64}} : OneOf{Union{Units.Meters,Units.Seconds}}
    plus(a::O, b::O) = O(plus(a.held, b.held))
    neg(a::O) = O(neg(a.held))
    @implement Addable O
end
end
using TraitWorld, .Pk, .Units
if ARGS[1] == "family"                                                   # stated for all unions, proved for each at its first use
    Core.eval(Pk, :(plus(a::OneOf{U}, b::OneOf{U}) where {U} = OneOf{U}(plus(a.held, b.held))))
    Core.eval(Pk, :(neg(a::OneOf{U}) where {U} = OneOf{U}(neg(a.held))))
    Core.eval(Pk, :(@implement Addable OneOf{U} where {U}))
end
show1(n, f) = (r = try repr(f()) catch e; "RAISES " * first(sprint(showerror, e), 330) end; println(rpad(n, 40), " => ", replace(r, "\n" => " | ")))
N = Union{Int,Float64}
for (n, v) in (("Vector{Union{Int,Float64}}", N[1, 2.0]), ("Vector{OneOf{Union{Int,Float64}}}", OneOf{N}[OneOf{N}(1), OneOf{N}(2.0)]),
               ("Vector{Union{Meters,Seconds}}", Union{Units.Meters,Units.Seconds}[Units.Meters(1), Units.Seconds(2)]))
    println("-- ", n)
    show1("first_two, no bound", () -> first_two(v)); show1("addup, a bound", () -> addup(v)); show1("both, a bound and one type", () -> both(v))
end
