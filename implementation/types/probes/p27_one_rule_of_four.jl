# P27: one generic method, checked at one type per variable (add2, as in P21). Four checked callers bind its variable
# to a box, to the trait, to a union, and to one type. The reference refuses the first at the caller (traits 14.1:
# "never bound at a kept form"). Meters and Seconds are members of Additive with no + between them.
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
mod("Gen: the generic package", quote
module Gen
using TraitWorld
@enforce_fully_typed @trait_module
export add2
function add2(v::Vector{T})::T where {T <: Additive}; v[1] + v[2]; end
end
end)
using .Gen
verdicts(Gen)
for (name, ET) in ((:CBox, :(Dynamic{Additive})), (:CTrait, :Additive), (:CUnion, :(Union{Meters, Seconds})), (:COne, :Meters), (:CNum, :(Union{Int, Float64})))
    mod("$name: a checked caller at Vector{$ET}", quote
        module $name
        using TraitWorld
        using ..Units, ..Gen
        @enforce_fully_typed @trait_module
        export call
        function call(v::Vector{$ET})::$ET; add2(v); end
        end
    end)
    isdefined(Main, name) && verdicts(getfield(Main, name))
end
println("--- the session's check of the generic method at each binding")
for ET in (Dynamic{Additive}, Additive, Union{Meters, Seconds}, Meters, Union{Int, Float64})
    tr(() -> TW.fully_typed(add2, (Vector{ET},)), "fully_typed(add2, (Vector{$ET},))")
end
println("--- run")
tr(() -> add2(Dynamic{Additive}[Dynamic{Additive}(Meters(1.0)), Dynamic{Additive}(Meters(2.0))]), "add2 at two boxes of Meters")
tr(() -> add2(Additive[Meters(1.0), Meters(2.0)]), "add2(Additive[Meters, Meters])")
tr(() -> add2(Additive[Meters(1.0), Seconds(2.0)]), "add2(Additive[Meters, Seconds])")
tr(() -> add2(Union{Meters, Seconds}[Meters(1.0), Seconds(2.0)]), "add2(Union[Meters, Seconds])")
