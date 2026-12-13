# FT-T1: why `convert(Union{Nothing, X}, x::X)` at a trait value is left to dispatch on the stage
using TraitWorld
const CC = Core.Compiler
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
interp = CC.NativeInterpreter()
at = Tuple{typeof(convert), Type{Union{Nothing, Shp}}, Shp}
args = Any[Core.Const(convert), Type{Union{Nothing, Shp}}, Shp]
println("declared_operation_result: ", CC.declared_operation_result(interp, args, at))
es = Any[]; CC.operation_entries!(es, typeof(convert), Type{Union{Nothing, Shp}}, 0); println("entries at Type{U}: ", es)
es = Any[]; CC.operation_entries!(es, typeof(convert), Shp, 0); println("entries at Shp: ", es)
println("methods: ", length(Base._methods_by_ftype(at, -1, Base.get_world_counter())))
for m in Base._methods_by_ftype(at, 10, Base.get_world_counter()); println("  ", m.method, " fully covers ", m.fully_covers); end
cv(v::Vector{Shp}) = convert(Union{Nothing, Shp}, v[1])
ci = code_typed(cv, (Vector{Shp},); optimize = false)[1]; println(ci)
