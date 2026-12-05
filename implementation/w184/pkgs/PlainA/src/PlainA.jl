module PlainA
# SplitA's plain twin: an abstract type with 64 subtypes, the sum by dynamic dispatch
abstract type Shape end
for k in 1:64
    T = Symbol(:H, k)
    @eval struct $T <: Shape; a::Float64; end
    @eval area(s::$T) = $(Float64(k)) * s.a
end
total(v::Vector{Shape}) = (s = 0.0; for d in v; s += area(d)::Float64; end; s)
vals() = Shape[getfield(@__MODULE__, Symbol(:H, k))(1.0) for k in 1:64]
precompile(total, (Vector{Shape},))
for x in vals(); precompile(area, (typeof(x),)); end
end
