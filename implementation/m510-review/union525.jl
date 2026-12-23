# m510-review: finding 525, a family over a union of element types.   union525.jl
using TraitWorld
@trait Q; @implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}
f(x::Q) = "the set's method"; f(x) = "the fallback"
for x in (Float64[], Int[], AbstractFloat[], Float32[]); println(rpad(typeof(x), 24), " <: Q ", typeof(x) <: Q, ", ", f(x)); end
