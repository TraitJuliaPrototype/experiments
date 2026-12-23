module FTypes
using TraitWorld
export Q, Q0, R, HT, HU, Bx, Fi, Fw
@trait Q; @trait Q0; @trait R
struct HT end; struct HU end; struct Bx{T}; n::Int; end; struct Fi{T<:Q}; x::Int; end; struct Fw{T}; v::Union{Nothing,Fi{T}}; end
end
