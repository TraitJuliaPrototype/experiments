# FT-T1: the call info inference records for `convert(Union{Nothing, X}, x::X)` at a trait value (stage)
using TraitWorld
const CC = Core.Compiler
@trait Shp begin
    ar(s::Shp)::Float64
end
struct Cir; r::Float64; end
@implement Shp Cir begin
    ar(c) = c.r
end
cv(x::Shp) = convert(Union{Nothing, Shp}, x)
mi = Base.method_instance(cv, (Shp,))
interp = CC.NativeInterpreter()
frame = CC.typeinf_frame(interp, mi, false)
for (i, st) in enumerate(frame.src.code)
    println(i, ": ", st, " :: ", frame.src.ssavaluetypes[i], "  info ", typeof(frame.stmt_info[i]))
    inf = frame.stmt_info[i]
    if inf isa CC.MethodMatchInfo
        println("   results ", [m.method.sig for m in inf.results.matches], " fully_covers ", inf.fullmatch, " ", inf.results.valid_worlds)
    elseif hasproperty(inf, :call)
        println("   ", inf)
    else
        println("   ", inf)
    end
end
