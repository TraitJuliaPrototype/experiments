module SplitB
using TraitWorld
@trait Shape begin
    area(s::Shape)::Float64
end
for k in 1:64
    T = Symbol(:H, k)
    @eval struct $T; a::Float64; end
    @eval area(s::$T) = $(Float64(k)) * s.a
    @eval @implement Shape $T
    @eval precompile(Base._split_pointer, (Type{typeof(area)}, Type{$T}, Type{Float64}, Type{Tuple{}}))
end
total(v::Vector{Dynamic{Shape}}) = (s = 0.0; for d in v; s += area(d); end; s)
vals() = [getfield(@__MODULE__, Symbol(:H, k))(1.0) for k in 1:64]
precompile(total, (Vector{Dynamic{Shape}},))
for x in vals(); precompile(area, (typeof(x),)); end
end
