# FT-T1: the method lookup inference makes for `convert(Union{Nothing, X}, x::X)` at a trait value, with and without
# Base's kept-form forwarders of `convert`
using TraitWorld
const CC = Core.Compiler
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
at = Tuple{typeof(convert), Type{Union{Nothing, Shp}}, Shp}
println("max_methods of convert: ", typeof(convert).name.max_methods)
interp = CC.NativeInterpreter()
for k in (1, 3, -1)
    r = CC.findall(at, CC.method_table(interp); limit = k)
    println("limit ", k, ": ", r === nothing ? "nothing (over the limit)" : [ (m.method.sig, m.fully_covers) for m in r.matches ])
end
r = ccall(:jl_matching_methods, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}), at, nothing, -1, 0, Base.get_world_counter(), Ref(typemin(UInt)), Ref(typemax(UInt)), Ref{Int32}(0))
println("all matching (ambiguity included): ", r isa Vector ? [m.method.sig for m in r] : r)
