# Finding 1322: a member with a variable at two places, `Tuple{T,T}`. Not repaired.
using TraitWorld
@trait P{T}; @implement P{T} Tuple{T,T} where {T<:Number}
m(::P{T}) where T = T; m(::Any) = :other
for v in ((1,2),(1,2.0)); println(v, " ", (v isa P, v isa P{Int}, v isa P{Number}, v isa (Tuple{T,T} where T<:Number)), " ", try m(v) catch e; sprint(showerror, e)[1:60] end); end
