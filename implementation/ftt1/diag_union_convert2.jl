# FT-T1: `convert(Union{Nothing, X}, x::X)` at a value known by its trait `X`, as ODECore's `ODESolution` stores its
# interpolant: the closed build's reading (fully_typed), on the stage and on the heads
using TraitWorld
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
struct Holder; s::Union{Nothing, Shp}; end
mk(v::Vector{Shp}) = Holder(v[1])
cv(v::Vector{Shp}) = convert(Union{Nothing, Shp}, v[1])
cv2(v::Vector{Shp}) = convert(Shp, v[1])
for (h, ts) in ((mk, (Vector{Shp},)), (cv, (Vector{Shp},)), (cv2, (Vector{Shp},)))
    r = fully_typed(h, ts)
    println(h, ": fully typed ", isfullytyped(r)); show(stdout, MIME"text/plain"(), r); println()
    println(code_typed(h, ts; optimize = true)[1])
end
