# FT-T1: which of `convert`'s kept-form forwarders makes `convert(Union{Nothing, X}, x::X)` at a trait value dynamic;
# and whether forwarders at the exact box `Dynamic{ConvertsTo{T}}` keep it static. Variant from ARGS[1]: D, C, exact
using TraitWorld
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
v = ARGS[1]
fw = [m for m in methods(convert) if occursin("ConvertsTo", string(m.sig)) && m.module === Base]
for m in fw
    isd = occursin("Dynamic", string(m.sig))
    (v == "D" && isd || v == "C" && !isd || v == "exact") && Base.delete_method(m)
end
if v == "exact"
    @eval Base function convert(::Type{T}, x::Core.Dynamic{ConvertsTo{T}}) where {T}
        $(Expr(:meta, :no_forwarder)); $(Expr(:meta, :kept_forwarding))
        convert(T, getfield(x, :object))
    end
end
cv(v::Vector{Shp}) = convert(Union{Nothing, Shp}, v[1])
println(v, ": ", code_typed(cv, (Vector{Shp},))[1].first.code[end-1:end])
if v == "exact"
    println("  box forwards: ", convert(Int, Core.Dynamic{ConvertsTo{Int}}(Int8(3))) === 3)
end
