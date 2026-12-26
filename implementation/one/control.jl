# Does the instrument see each kind of binding? The caller and callee of the review's P27, and one of each place, by calls.jl's own steps.
using TraitWorld
include("bindings.jl")
const B = TraitWorld.Bounds
module Units
export Meters, Seconds
struct Meters; v::Float64; end
struct Seconds; v::Float64; end
Base.:+(a::Meters, b::Meters) = Meters(a.v + b.v); Base.:-(a::Meters, b::Meters) = Meters(a.v - b.v); Base.:-(a::Meters) = Meters(-a.v); Base.zero(::Union{Meters,Type{Meters}}) = Meters(0.0)
end
@implement Additive Units.Meters
module Gen
using TraitWorld
@warn_not_fully_typed @trait_module
export add2, firstof, zeroof, len, Pair2, relay
add2(v::Vector{T}) where {T<:Additive} = (v[1] + v[2])::T
firstof(v::Vector{T}) where {T} = v[1]::T
zeroof(::Type{T}) where {T<:Additive} = zero(T)::T
len(xs::Iterable{T}) where {T} = (n = 0; for x in xs; n += 1; end; n)::Int
struct Pair2{T}; a::T; b::T; end
relay(v::Vector{T}) where {T<:Additive} = add2(v)::T
end
using .Gen, .Units
module Call
using TraitWorld, ..Gen, ..Units
@warn_not_fully_typed @trait_module
export f_box, f_trait, f_missing, f_nothing, f_union, f_any, f_abstract, f_one, f_type, f_place, f_inner, f_ctor
f_box(v::Vector{Dynamic{Additive}}) = add2(v)
f_trait(v::Vector{Additive}) = add2(v)
f_missing(v::Vector{Union{Missing,Float64}}) = firstof(v)
f_nothing(v::Vector{Union{Nothing,Float64}}) = firstof(v)
f_union(v::Vector{Union{Int,Float64}}) = add2(v)
f_any(v::Vector{Any}) = firstof(v)
f_abstract(v::Vector{Real}) = firstof(v)
f_one(v::Vector{Meters}) = relay(v)
f_type() = zeroof(Union{Int,Float64})
f_place(v::Vector{Union{Int,Float64}}) = len(v)
f_inner(x::Float64) = firstof(Union{Missing,Float64}[x])
f_ctor(x::Int, y::Float64) = Pair2{Union{Int,Float64}}(x, y)
end
push!(Bindings.EXTRA, Gen, Call)
function run_()
    B.reset!(); B.SEEN[] = Set{Any}(); B.check_bounds(Call); B.check_bounds(Gen); seen = B.SEEN[]; B.SEEN[] = nothing
    rows = Any[]; ent = Any[]
    for (mi, pc, sig) in seen, (m, sps) in Bindings.matches(sig, Base.get_world_counter())
        l = string("line ", B.line_of(mi.def, pc)); Bindings.rows!(rows, mi, l, m, sps, sig); Bindings.enters!(ent, mi, l, m, sig)
    end
    Bindings.print_rows("CONTROL", rows); Bindings.print_rows("ENTER", ent; all = true)
end
Base.invokelatest(run_)
