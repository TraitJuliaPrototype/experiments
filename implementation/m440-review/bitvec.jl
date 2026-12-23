# m440-review (E-865): a type made at the declaration, in a field without a parameter, that wraps the declared type: does an
# application that finds it ask?      bitvec.jl
using TraitWorld; @trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end
bit(t) = ccall(:jl_applies_bounds, Cint, (Any, Cint), t, 0)
struct A2{T}; n::Vector{A2{HT}}; f::Union{Nothing,Fi{T}}; end
struct A3{T}; f::Union{Nothing,Fi{T}}; n::Vector{A3{HT}}; end
struct A4{T}; m::Tuple{A4{T}}; n::Union{Nothing,Vector{Vector{A4{HT}}}}; f::Union{Nothing,Fi{T}}; end
struct B2{T}; f::Union{Nothing,Fi{T}}; end
const AV{S} = Vector{S}; const V2{T} = Vector{A2{T}}; const V3{T} = Vector{A3{T}}; const V4{T} = Vector{Vector{A4{T}}}; const W2{T} = Vector{B2{T}}
ask(f) = try string(f()) catch e; string(typeof(e)) end
for (n, f, t) in (("A2", () -> V2{HT}, () -> fieldtype(A2, 1)), ("A3", () -> V3{HT}, () -> fieldtype(A3, 2)), ("A4", () -> V4{HT}, () -> fieldtype(A4, 2)), ("control", () -> W2{HT}, () -> Vector{Int}))
    println(n, ": the alias at HT ", ask(f), ", the field's type ", ask(t), ", its bit ", ask(() -> bit(Base.unwrap_unionall(t()))))
end
