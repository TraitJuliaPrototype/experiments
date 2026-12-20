# w336 (compiler C-197): a member of a `Union` in a method's signature that holds no set but a type variable of the
# signature. `VG{P} <: AbstractVector{Int}` is also a member of `Grow` by its pattern, whose check fails (`gsz` returns
# `1.5`). `uv(x::Union{AbstractVector{T}, Grow}) where T` at `VG{Int}()`: the match goes through `AbstractVector{T}` and
# uses no membership, so the rule (compiler §10.4) asks nothing and the call returns `length(x)`, 1. The control `uw` has
# the set-free member without a type variable. `uv2` needs GW's membership at its second argument, so the match does not
# hold with no membership; the rule still asks nothing of VG, and the call returns 3 (compiler C-197's remainder).
#     julia --project=<TraitWorld> c197.jl
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct VG{P} <: AbstractVector{Int}; end
Base.size(::VG) = (1,)
Base.getindex(::VG, i::Int) = 1
gsz(::VG) = 1.5
@implement Grow VG{P} where {P}
uv(x::Union{AbstractVector{T}, Grow}) where {T} = length(x)
uw(x::Union{AbstractVector{Int}, Grow}) = length(x)
uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where {T} = length(x) + gsz(y)
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 90) end
answer() = let r = get(TraitWorld._CHECKED, (VG{Int}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
println("c197: uw(VG{Int}()): ", run1(uw, VG{Int}()), "; the answer at VG{Int64}: ", answer())
println("c197: uv(VG{Int}()): ", run1(uv, VG{Int}()), "; the answer at VG{Int64}: ", answer())
println("c197: uv2(VG{Int}(), GW(1)): ", run1(x -> uv2(x, GW(1)), VG{Int}()), "; the answer at VG{Int64}: ", answer())
