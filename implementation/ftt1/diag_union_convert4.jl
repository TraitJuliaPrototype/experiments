# FT-T1: the union convert at a trait value with Base's kept forms' forwarding of `convert` deleted (a hypothesis test)
using TraitWorld
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
cv(v::Vector{Shp}) = convert(Union{Nothing, Shp}, v[1])
show_last(ci) = println(ci.first.code[end-1:end])
show_last(code_typed(cv, (Vector{Shp},))[1])
fw = [m for m in methods(convert) if occursin("ConvertsTo", string(m.sig)) && m.module === Base]
println("forwarders: ", fw)
foreach(Base.delete_method, fw)
cv2(v::Vector{Shp}) = convert(Union{Nothing, Shp}, v[1])
show_last(code_typed(cv2, (Vector{Shp},))[1])
